# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Import::SourceUsers::GenerateCsvService, feature_category: :importers do
  let(:import_source_user) { create(:import_source_user) }
  let(:current_user) { import_source_user.namespace.owner }
  let(:namespace) { import_source_user.namespace }
  let(:service) { described_class.new(namespace, current_user: current_user) }

  describe '#execute' do
    context 'when the user is a namespace owner' do
      it 'returns spreadsheet data' do
        result = service.execute

        expect(result).to be_success

        csv_data = CSV.parse(result.payload)

        expect(csv_data[0]).to match_array(described_class::HEADERS)
        expect(csv_data[1]).to match_array([
          import_source_user.source_hostname,
          import_source_user.import_type,
          import_source_user.source_user_identifier,
          import_source_user.source_name,
          import_source_user.source_username,
          '',
          ''
        ])
      end
    end

    context 'when current user does not have permission' do
      let(:current_user) { create(:user) }

      it 'returns error no permissions' do
        result = service.execute

        expect(result).to be_error
        expect(result.message).to eq('You do not have permission to view import source users for this namespace')
      end
    end
  end
end
