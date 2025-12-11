# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::BulkDeleteExpiredJobArtifactsWorker, :clean_gitlab_redis_shared_state,
  feature_category: :job_artifacts do
  let(:worker) { described_class.new }
  let(:queue_key) { Ci::ScheduleBulkDeleteJobArtifactCronWorker::QUEUE_KEY }
  let(:processing_key) { Ci::ScheduleBulkDeleteJobArtifactCronWorker::PROCESSING_KEY }
  let(:lock_prefix) { Ci::ScheduleBulkDeleteJobArtifactCronWorker::PARTITION_LOCK_KEY_PREFIX }
  let(:partition_count) { Ci::ScheduleBulkDeleteJobArtifactCronWorker::PARTITION_COUNT }

  it 'is a limited capacity worker' do
    expect(described_class.new).to be_a(LimitedCapacity::Worker)
  end

  describe '.max_running_jobs_limit' do
    context 'when bulk_delete_job_artifacts_high_concurrency is enabled' do
      before do
        stub_feature_flags(bulk_delete_job_artifacts_high_concurrency: true)
      end

      it { expect(described_class.max_running_jobs_limit).to eq(10) }
    end

    context 'when bulk_delete_job_artifacts_high_concurrency is disabled' do
      before do
        stub_feature_flags(bulk_delete_job_artifacts_high_concurrency: false)
      end

      it { expect(described_class.max_running_jobs_limit).to eq(5) }
    end
  end

  describe '#perform_work' do
    let(:test_partition) { 0 }

    before do
      Gitlab::Redis::SharedState.with do |redis|
        redis.rpush(queue_key, [test_partition])
      end
    end

    context 'when there are expired artifacts' do
      let_it_be(:project) { create(:project) }
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }

      let!(:expired_artifact) do
        create(:ci_job_artifact, :archive,
          job: create(:ci_build, pipeline: pipeline),
          expire_at: 1.day.ago,
          locked: Ci::JobArtifact.lockeds[:unlocked])
      end

      before do
        allow_next_instance_of(described_class) do |instance|
          call_count = 0
          allow(instance).to receive(:get_artifacts) do |_partition|
            call_count += 1
            if call_count == 1
              Ci::JobArtifact.where(id: expired_artifact.id)
            else
              Ci::JobArtifact.none
            end
          end
        end
      end

      it 'destroys expired artifacts and logs metadata' do
        expect(worker).to receive(:log_extra_metadata_on_done).with(:destroyed_job_artifacts_count, 1)
        expect(worker).to receive(:log_extra_metadata_on_done).with(:partition, test_partition)

        expect { worker.perform_work }.to change { Ci::JobArtifact.count }.by(-1)
      end

      it 'completes full queue lifecycle: queue -> processing -> queue' do
        worker.perform_work

        Gitlab::Redis::SharedState.with do |redis|
          expect(redis.lrange(queue_key, 0, -1).map(&:to_i)).to eq([test_partition])
          expect(redis.llen(processing_key)).to eq(0)
          expect(redis.exists?("#{lock_prefix}#{test_partition}")).to be(false)
        end
      end
    end

    context 'when there are no expired artifacts' do
      it 'logs zero destroyed artifacts' do
        expect(worker).to receive(:log_extra_metadata_on_done).with(:destroyed_job_artifacts_count, 0)
        expect(worker).to receive(:log_extra_metadata_on_done).with(:partition, test_partition)

        worker.perform_work
      end

      it 'still completes the queue lifecycle correctly' do
        worker.perform_work

        Gitlab::Redis::SharedState.with do |redis|
          expect(redis.lrange(queue_key, 0, -1).map(&:to_i)).to eq([test_partition])
          expect(redis.llen(processing_key)).to eq(0)
          expect(redis.exists?("#{lock_prefix}#{test_partition}")).to be(false)
        end
      end
    end

    context 'when claiming a partition' do
      it 'moves partition to processing list and sets lock during work' do
        allow_next_instance_of(described_class) do |instance|
          allow(instance).to receive(:get_artifacts) do |_partition|
            # Verify state during processing
            Gitlab::Redis::SharedState.with do |redis|
              # Queue should be empty
              expect(redis.llen(queue_key)).to eq(0)

              # Partition should be in processing list
              processing = redis.lrange(processing_key, 0, -1).map(&:to_i)
              expect(processing).to eq([test_partition])

              # Lock should exist with TTL
              expect(redis.exists?("#{lock_prefix}#{test_partition}")).to be(true)
              ttl = redis.ttl("#{lock_prefix}#{test_partition}")
              expect(ttl).to be > 0
              expect(ttl).to be <= described_class::PARTITION_LOCK_TTL.to_i
            end

            Ci::JobArtifact.none
          end
        end

        worker.perform_work
      end
    end

    context 'when artifacts are locked or trace type' do
      let_it_be(:project) { create(:project) }
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }

      let!(:locked_artifact) do
        create(:ci_job_artifact, :archive,
          job: create(:ci_build, pipeline: pipeline),
          expire_at: 1.day.ago,
          locked: Ci::JobArtifact.lockeds[:artifacts_locked])
      end

      let!(:trace_artifact) do
        create(:ci_job_artifact, :trace,
          job: create(:ci_build, pipeline: pipeline),
          expire_at: 1.day.ago,
          locked: Ci::JobArtifact.lockeds[:unlocked])
      end

      it 'does not destroy locked or trace artifacts' do
        expect { worker.perform_work }.not_to change { Ci::JobArtifact.count }

        expect(Ci::JobArtifact.exists?(locked_artifact.id)).to be(true)
        expect(Ci::JobArtifact.exists?(trace_artifact.id)).to be(true)
      end
    end

    context 'when artifacts are not expired yet' do
      let_it_be(:project) { create(:project) }
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }

      let!(:future_artifact) do
        create(:ci_job_artifact, :archive,
          job: create(:ci_build, pipeline: pipeline),
          expire_at: 1.day.from_now,
          locked: Ci::JobArtifact.lockeds[:unlocked])
      end

      it 'does not destroy artifacts not yet expired' do
        expect { worker.perform_work }.not_to change { Ci::JobArtifact.count }

        expect(Ci::JobArtifact.exists?(future_artifact.id)).to be(true)
      end
    end

    context 'when queue is empty' do
      before do
        Gitlab::Redis::SharedState.with do |redis|
          redis.del(queue_key)
        end
      end

      it 'returns early without processing' do
        expect(worker).not_to receive(:log_extra_metadata_on_done)
        expect(worker).not_to receive(:destroy_batch)

        worker.perform_work
      end

      it 'does not modify processing list or create locks' do
        worker.perform_work

        Gitlab::Redis::SharedState.with do |redis|
          expect(redis.llen(processing_key)).to eq(0)
        end
      end
    end

    context 'when an error occurs during processing' do
      before do
        allow_next_instance_of(described_class) do |instance|
          allow(instance).to receive(:get_artifacts).and_raise(StandardError, 'test error')
        end
      end

      it 'still releases partition, clears lock, and returns to queue' do
        expect { worker.perform_work }.to raise_error(StandardError, 'test error')

        Gitlab::Redis::SharedState.with do |redis|
          expect(redis.lrange(queue_key, 0, -1).map(&:to_i)).to eq([test_partition])
          expect(redis.llen(processing_key)).to eq(0)
          expect(redis.exists?("#{lock_prefix}#{test_partition}")).to be(false)
        end
      end
    end
  end

  describe '#remaining_work_count' do
    context 'when there are expired artifacts' do
      let_it_be(:project) { create(:project) }
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
      let_it_be(:expired_artifact) do
        create(:ci_job_artifact, :archive,
          job: create(:ci_build, pipeline: pipeline),
          expire_at: 1.day.ago,
          locked: Ci::JobArtifact.lockeds[:unlocked])
      end

      it 'returns 999 when expired artifacts exist' do
        expect(worker.remaining_work_count).to eq(999)
      end
    end

    context 'when there are no expired artifacts' do
      it 'returns 0' do
        expect(worker.remaining_work_count).to eq(0)
      end
    end
  end

  describe '#max_running_jobs' do
    it 'delegates to class method' do
      expect(worker.max_running_jobs).to eq(described_class.max_running_jobs_limit)
    end
  end

  describe 'constants' do
    it 'has PARTITION_LOCK_TTL longer than LOOP_TIMEOUT' do
      expect(described_class::PARTITION_LOCK_TTL).to be > described_class::LOOP_TIMEOUT
    end
  end
end
