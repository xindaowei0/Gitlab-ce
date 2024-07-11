# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Users::ReassignPlaceholderUserRecordsWorker, feature_category: :importers do
  let(:import_source_user) do
    create(:import_source_user, :with_placeholder_user, :with_reassign_to_user, :reassignment_in_progress)
  end

  let(:job_args) { import_source_user.id }

  describe '#perform' do
    before do
      allow(Users::ReassignPlaceholderUserRecordsService).to receive(:new).and_call_original
    end

    it_behaves_like 'an idempotent worker' do
      it 'enqueues service to map records to real users' do
        expect(Users::ReassignPlaceholderUserRecordsService).to receive(:new).once

        perform_multiple(job_args)
      end

      context 'when import source user is not reassignment_in_progress status' do
        let(:import_source_user) { create(:import_source_user, :awaiting_approval) }

        it 'does not enqueue service to map records to real users' do
          expect(Users::ReassignPlaceholderUserRecordsService).not_to receive(:new)

          perform_multiple(job_args)
        end
      end

      context 'when the feature flag is disabled' do
        it 'does not enqueue service to map records to real users' do
          stub_feature_flags(bulk_import_user_mapping: false)

          expect(Users::ReassignPlaceholderUserRecordsService).not_to receive(:new)

          perform_multiple(job_args)
        end
      end
    end
  end

  describe '#sidekiq_retries_exhausted' do
    it 'logs the failure and sets the source user status to failed', :aggregate_failures do
      exception = StandardError.new('Some error')

      expect(::Import::Framework::Logger).to receive(:error).with({
        message: 'Failed to reassign placeholder user',
        error: exception.message,
        source_user_id: import_source_user.id
      })

      described_class.sidekiq_retries_exhausted_block.call({ 'args' => job_args }, exception)

      expect(import_source_user.reload.failed?).to eq(true)
    end
  end
end
