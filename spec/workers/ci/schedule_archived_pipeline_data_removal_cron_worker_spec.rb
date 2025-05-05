# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::ScheduleArchivedPipelineDataRemovalCronWorker, :clean_gitlab_redis_shared_state, feature_category: :continuous_integration do
  let_it_be(:project) { create(:project) }

  let_it_be(:old_pipelines) do
    [
      create(:ci_pipeline, :with_job, :success,  project: project, created_at: 11.years.ago),
      create(:ci_pipeline, :with_job, :failed,   project: project, created_at:  9.years.ago),
      create(:ci_pipeline, :with_job, :canceled, project: project, created_at:  4.years.ago),
      create(:ci_pipeline, :with_job, :skipped,  project: project, created_at:  2.years.ago)
    ]
  end

  let_it_be(:new_pipeline) do
    create(:ci_pipeline, :with_job, :success, project: project, created_at: 1.week.ago)
  end

  let(:redis_queue_ids) do
    Gitlab::Redis::SharedState.with do |redis|
      redis.lrange(worker.send(:queue_key), 0, -1).map(&:to_i)
    end
  end

  before do
    stub_application_setting(archive_builds_in_seconds: 1.month.to_i)
  end

  describe '#perform' do
    let(:worker) { described_class.new }
    let(:old_pipeline_ids) { old_pipelines.map(&:id) }

    subject(:perform) { worker.perform }

    it 'adds Pipelines beyond the archive cutoff to the queue' do
      perform

      expect(redis_queue_ids).to match_array(old_pipeline_ids)
    end

    context 'when all the Ci::BuildMetadata records have blank config_options and blank config_variables' do
      before do
        old_pipelines.flat_map(&:builds).each do |build|
          build.metadata.update!(config_options: nil, config_variables: nil)
        end
      end

      it 'does not add the Pipeline' do
        perform

        expect(redis_queue_ids).to be_empty
      end
    end

    context 'with an additional offset' do
      before do
        allow_next_instance_of(Ci::ScheduleArchivedPipelineDataRemovalCronWorker) do |worker|
          allow(worker).to receive(:additional_offset).and_return(5.years)
        end
      end

      it 'adds Pipelines beyond the archive cutoff to the queue' do
        perform

        expect(redis_queue_ids).to match_array(old_pipeline_ids.first(2))
      end
    end

    it_behaves_like 'an idempotent worker' do
      it 'executes the service' do
        expect { perform }.not_to raise_error
      end
    end
  end
end
