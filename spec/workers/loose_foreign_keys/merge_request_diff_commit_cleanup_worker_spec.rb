# frozen_string_literal: true

require 'spec_helper'

RSpec.describe LooseForeignKeys::MergeRequestDiffCommitCleanupWorker, feature_category: :source_code_management do
  let(:worker) { described_class.new }

  describe '#perform' do
    it 'passes the correct worker_class to ProcessDeletedRecordsService' do
      expect(LooseForeignKeys::ProcessDeletedRecordsService).to receive(:new).with(
        hash_including(worker_class: described_class)
      ).and_call_original

      allow_next_instance_of(LooseForeignKeys::ProcessDeletedRecordsService) do |service|
        allow(service).to receive(:execute).and_return({ delete_count: 0, update_count: 0 })
      end

      worker.perform
    end

    it 'inherits all behavior from the parent CleanupWorker' do
      # Verify it includes the same modules through inheritance
      expect(described_class.ancestors).to include(ApplicationWorker)
      expect(described_class.ancestors).to include(Gitlab::ExclusiveLeaseHelpers)
      # rubocop: disable Scalability/CronWorkerContext -- Testing cronjob worker inheritance
      expect(described_class.ancestors).to include(CronjobQueue)
      # rubocop: enable Scalability/CronWorkerContext

      # Verify it has the same configuration as parent
      expect(described_class.get_sidekiq_options['retry']).to be_falsey
      # Both workers use 'default' queue in test environment, but have cronjob queue_namespace
      parent_queue = LooseForeignKeys::CleanupWorker.get_sidekiq_options['queue']
      expect(described_class.get_sidekiq_options['queue']).to eq(parent_queue)
      expect(described_class.get_sidekiq_options['queue_namespace']).to eq(:cronjob)
    end
  end
end
