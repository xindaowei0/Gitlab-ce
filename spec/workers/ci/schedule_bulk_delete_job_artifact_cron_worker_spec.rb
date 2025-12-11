# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::ScheduleBulkDeleteJobArtifactCronWorker, :clean_gitlab_redis_shared_state,
  feature_category: :job_artifacts do
  let(:worker) { described_class.new }
  let(:queue_key) { described_class::QUEUE_KEY }
  let(:processing_key) { described_class::PROCESSING_KEY }
  let(:lock_prefix) { described_class::PARTITION_LOCK_KEY_PREFIX }
  let(:partition_count) { described_class::PARTITION_COUNT }

  it { is_expected.to include_module(CronjobQueue) }
  it { expect(described_class.idempotent?).to be_truthy }

  describe '#perform' do
    context 'when bulk_delete_job_artifacts feature flag is disabled' do
      before do
        stub_feature_flags(bulk_delete_job_artifacts: false)
      end

      it 'does not enqueue partitions or trigger worker' do
        expect(Ci::BulkDeleteExpiredJobArtifactsWorker).not_to receive(:perform_with_capacity)

        worker.perform

        Gitlab::Redis::SharedState.with do |redis|
          expect(redis.exists?(queue_key)).to be(false)
        end
      end
    end

    context 'when queue is empty (initial setup or Redis flush)' do
      it 'initializes queue with all partitions and triggers worker' do
        expect(Ci::BulkDeleteExpiredJobArtifactsWorker).to receive(:perform_with_capacity)

        worker.perform

        Gitlab::Redis::SharedState.with do |redis|
          partitions = redis.lrange(queue_key, 0, -1).map(&:to_i)
          expect(partitions).to match_array((0...partition_count).to_a)
        end
      end
    end

    context 'when queue already has all partitions' do
      before do
        Gitlab::Redis::SharedState.with do |redis|
          redis.rpush(queue_key, (0...partition_count).to_a)
        end
      end

      it 'does not add duplicate partitions' do
        worker.perform

        Gitlab::Redis::SharedState.with do |redis|
          partitions = redis.lrange(queue_key, 0, -1).map(&:to_i)
          expect(partitions.size).to eq(partition_count)
        end
      end
    end

    context 'when some partitions are in processing list with active locks' do
      let(:processing_partitions) { [0, 1, 2] }
      let(:queued_partitions) { (3...partition_count).to_a }

      before do
        Gitlab::Redis::SharedState.with do |redis|
          redis.rpush(queue_key, queued_partitions)
          processing_partitions.each do |p|
            redis.rpush(processing_key, p.to_s)
            redis.set("#{lock_prefix}#{p}", Time.current.to_i, ex: 10.minutes.to_i)
          end
        end
      end

      it 'does not recover partitions that have active locks' do
        worker.perform

        Gitlab::Redis::SharedState.with do |redis|
          queue_partitions = redis.lrange(queue_key, 0, -1).map(&:to_i)
          processing = redis.lrange(processing_key, 0, -1).map(&:to_i)

          expect(queue_partitions).to match_array(queued_partitions)
          expect(processing).to match_array(processing_partitions)
        end
      end
    end

    context 'when partitions are stuck in processing (worker crashed, lock expired)' do
      let(:stuck_partitions) { [5, 10] }
      let(:active_partition) { 6 }
      let(:queued_partitions) { (0...partition_count).to_a - stuck_partitions - [active_partition] }

      before do
        Gitlab::Redis::SharedState.with do |redis|
          redis.rpush(queue_key, queued_partitions)

          # Stuck partitions - in processing but NO lock (TTL expired)
          stuck_partitions.each do |p|
            redis.rpush(processing_key, p.to_s)
            # No lock set - simulates expired TTL
          end

          # Active partition - in processing WITH lock
          redis.rpush(processing_key, active_partition.to_s)
          redis.set("#{lock_prefix}#{active_partition}", Time.current.to_i, ex: 10.minutes.to_i)
        end
      end

      it 'recovers stuck partitions but not active ones' do
        worker.perform

        Gitlab::Redis::SharedState.with do |redis|
          queue_partitions = redis.lrange(queue_key, 0, -1).map(&:to_i)
          processing = redis.lrange(processing_key, 0, -1).map(&:to_i)

          # Stuck partitions should be back in queue
          expect(queue_partitions).to include(*stuck_partitions)

          # Active partition should still be in processing
          expect(processing).to eq([active_partition])

          # Stuck partitions should be removed from processing
          expect(processing).not_to include(*stuck_partitions)
        end
      end
    end

    context 'when partitions are missing entirely' do
      let(:missing_partitions) { [10, 20, 30] }
      let(:queued_partitions) { (0...partition_count).to_a - missing_partitions }

      before do
        Gitlab::Redis::SharedState.with do |redis|
          redis.rpush(queue_key, queued_partitions)
        end
      end

      it 'restores missing partitions to queue' do
        worker.perform

        Gitlab::Redis::SharedState.with do |redis|
          queue_partitions = redis.lrange(queue_key, 0, -1).map(&:to_i)
          expect(queue_partitions).to include(*missing_partitions)
          expect(queue_partitions.size).to eq(partition_count)
        end
      end
    end

    context 'when partition is in processing but lock just expired' do
      let(:recently_crashed_partition) { 42 }
      let(:queued_partitions) { (0...partition_count).to_a - [recently_crashed_partition] }

      before do
        Gitlab::Redis::SharedState.with do |redis|
          redis.rpush(queue_key, queued_partitions)
          redis.rpush(processing_key, recently_crashed_partition.to_s)
          # No lock - simulates TTL just expired
        end
      end

      it 'recovers the partition' do
        worker.perform

        Gitlab::Redis::SharedState.with do |redis|
          queue_partitions = redis.lrange(queue_key, 0, -1).map(&:to_i)
          processing = redis.lrange(processing_key, 0, -1).map(&:to_i)

          expect(queue_partitions).to include(recently_crashed_partition)
          expect(processing).to be_empty
        end
      end
    end
  end

  describe 'constants' do
    it 'has PARTITION_COUNT set to 100' do
      expect(described_class::PARTITION_COUNT).to eq(10_000)
    end

    it 'uses hash tags for Redis Cluster compatibility' do
      expect(described_class::QUEUE_KEY).to include('{bulk_delete_artifacts}')
      expect(described_class::PROCESSING_KEY).to include('{bulk_delete_artifacts}')
      expect(described_class::PARTITION_LOCK_KEY_PREFIX).to include('{bulk_delete_artifacts}')
    end
  end
end
