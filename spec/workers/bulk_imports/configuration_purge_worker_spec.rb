# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BulkImports::ConfigurationPurgeWorker, feature_category: :importers do
  describe '#perform' do
    let(:worker) { described_class.new }
    let(:entity_id) { 1 }
    let(:bulk_import) { instance_double(BulkImport, id: entity_id) }
    let(:logger_attributes) { { foo: 'bar' } }

    before do
      allow(worker).to receive_message_chain(:logger, :default_attributes).and_return(logger_attributes)
    end

    context 'when bulk import exists and is completed' do
      before do
        allow(::BulkImports).to receive(:find_by_id).with(entity_id).and_return(bulk_import)
        allow(bulk_import).to receive(:completed?).and_return(true)
      end

      it 'purges the configuration' do
        expect(bulk_import).to receive(:purge_configuration!)

        worker.perform(entity_id)
      end

      context 'when purge raises RecordNotDestroyed error' do
        let(:error) { ActiveRecord::RecordNotDestroyed.new('', bulk_import) }
        let(:expected_attributes) do
          {
            message: "Failed to purge bulk import configuration due to validation errors",
            foo: 'bar'
          }
        end

        before do
          allow(bulk_import).to receive(:purge_configuration!).and_raise(error)
          allow(Gitlab::ErrorTracking).to receive(:track_exception)
        end

        it 'tracks the exception' do
          expect(Gitlab::ErrorTracking).to receive(:track_exception).with(
            error,
            expected_attributes
          )

          worker.perform(entity_id)
        end
      end
    end

    context 'when bulk import does not exist' do
      before do
        allow(::BulkImports).to receive(:find_by_id).with(entity_id).and_return(nil)
      end

      it 'returns early without error' do
        expect { worker.perform(entity_id) }.not_to raise_error
      end
    end

    context 'when bulk import exists but is not completed' do
      before do
        allow(::BulkImports).to receive(:find_by_id).with(entity_id).and_return(bulk_import)
        allow(bulk_import).to receive(:completed?).and_return(false)
      end

      it 'returns early without purging' do
        expect(bulk_import).not_to receive(:purge_configuration!)

        worker.perform(entity_id)
      end
    end
  end
end
