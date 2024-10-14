# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkImports::RelationBatchExportWorker, feature_category: :importers do
  let_it_be(:user) { create(:user) }
  let_it_be(:batch) { create(:bulk_import_export_batch) }

  let(:job_args) { [user.id, batch.id] }

  describe '#perform' do
    subject(:perform) { described_class.new.perform(user.id, batch.id) }

    include_examples 'an idempotent worker' do
      it 'executes RelationBatchExportService' do
        service = instance_double(BulkImports::RelationBatchExportService)

        expect(BulkImports::RelationBatchExportService)
          .to receive(:new)
          .with(user, batch)
          .twice.and_return(service)
        expect(service).to receive(:execute).twice

        perform_multiple(job_args)
      end
    end

    context 'when the max number of exports have already started' do
      let!(:existing_export) { create(:bulk_import_export_batch, :started) }

      before do
        allow(::Gitlab::CurrentSettings).to receive(:concurrent_relation_batch_export_limit).and_return(1)
      end

      it 'does not start the export and schedules it for later' do
        expect(described_class).to receive(:perform_in).with(described_class::PERFORM_DELAY, user.id, batch.id)

        expect(BulkImports::RelationBatchExportService).not_to receive(:new)

        perform
      end
    end
  end

  describe '.sidekiq_retries_exhausted' do
    let(:job) { { 'args' => job_args } }

    it 'sets export status to failed and tracks the exception' do
      portable = batch.export.portable

      expect(Gitlab::ErrorTracking)
        .to receive(:track_exception)
        .with(kind_of(StandardError), portable_id: portable.id, portable_type: portable.class.name)

      described_class.sidekiq_retries_exhausted_block.call(job, StandardError.new('*' * 300))

      expect(batch.reload.failed?).to eq(true)
      expect(batch.error.size).to eq(255)
    end
  end
end
