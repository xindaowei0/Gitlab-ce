# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::Propagation::InheritedSettingsService, feature_category: :integrations do
  let_it_be(:integration) { create(:telegram_integration) }
  let_it_be(:default_integration) { create(:telegram_integration, :instance) }
  let(:service) { described_class.new(integration, default_integration) }

  describe '#execute' do
    subject(:result)  { service.execute }

    context 'without default organization' do
      let(:default_integration) { nil }

      it 'returns an error response' do
        result

        expect(result).to be_error
        expect(result.message).to eq('Default integration not found.')
      end
    end

    context 'when the update is successful' do
      it 'sets the inherit_from_id to the default_integration id' do
        allow_next_instance_of(Integrations::Propagation::BulkUpdateService) do |instance|
          allow(instance).to receive(:execute).and_return(true)
        end

        expect { result }.to change { integration.reload.inherit_from_id }.from(nil).to(default_integration.id)
      end

      it 'calls the BulkUpdateService' do
        bulk_update_service = instance_double(Integrations::Propagation::BulkUpdateService)
        allow(Integrations::Propagation::BulkUpdateService).to receive(:new).and_return(bulk_update_service)
        allow(bulk_update_service).to receive(:execute)

        result

        expect(Integrations::Propagation::BulkUpdateService).to have_received(:new).with(default_integration,
          [integration])
        expect(bulk_update_service).to have_received(:execute)
      end

      it 'returns a success response' do
        allow_next_instance_of(Integrations::Propagation::BulkUpdateService) do |instance|
          allow(instance).to receive(:execute).and_return(true)
        end

        result

        expect(result).to be_success
        expect(result.payload).to eq(integration)
      end
    end

    context 'when the update fails' do
      it 'returns an error response' do
        allow(integration).to receive(:save).and_return(false)

        result

        expect(result).to be_error
        expect(result.message).to eq('Failed to update integration.')
      end
    end
  end
end
