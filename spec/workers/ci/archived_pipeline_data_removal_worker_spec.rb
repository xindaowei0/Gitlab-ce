# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::ArchivedPipelineDataRemovalWorker, :clean_gitlab_redis_shared_state, feature_category: :continuous_integration do
  let(:worker)   { described_class.new }
  let(:pipeline) { create(:ci_pipeline, :with_job, :success) }
  let(:metadata) { pipeline.builds.first.metadata }

  subject(:perform_work) { worker.perform_work }

  before do
    Gitlab::Redis::SharedState.with do |redis|
      redis.rpush(Ci::ArchivedPipelineDataRemovalWorker::QUEUE_KEY, pipeline.id)
    end
  end

  describe '#perform_work' do
    let(:original_config_options) { metadata.config_options }
    let(:original_config_variables) { metadata.config_variables }

    it 'clears the intended metadata columns values' do
      expect { perform_work }.to change { [metadata.reload.config_options, metadata.reload.config_variables] }
        .from([original_config_options, original_config_variables])
        .to([nil, nil])
    end
  end
end
