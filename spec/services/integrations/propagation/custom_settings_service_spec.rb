# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::Propagation::CustomSettingsService, feature_category: :integrations do
  let_it_be(:integration) { create(:telegram_integration) }
  let(:attributes) { { thread: 123 } }
  let(:service) { described_class.new(integration, attributes) }

  describe '#execute' do
    subject(:result) { service.execute }

    context 'when the integration is present' do
      context 'and the update is successful' do
        it 'returns a success response' do
          result

          expect(result).to be_success
          expect(result.payload).to eq(integration)
        end

        it 'sets inherit_from_id to nil' do
          result

          expect(integration.inherit_from_id).to be_nil
        end

        it 'updates the integration with the given attributes' do
          expect { result }.to change { integration.reload.thread }.from(nil).to(123)
        end
      end

      context 'and the update fails' do
        let(:attributes) { { thread: "invalid" } }

        it 'returns an error response' do
          result

          expect(result).to be_error
          expect(result.message).to eq('Failed to update integration.')
        end
      end
    end

    context 'when the integration is not present' do
      let(:integration) { nil }

      it 'returns an error response' do
        result

        expect(result).to be_error
        expect(result.message).to eq('Integration not found.')
      end
    end
  end
end
