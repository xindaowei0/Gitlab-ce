# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe SetMaxNumberOfVulnerabilitiesPerProjectInApplicationSettingsTable, feature_category: :vulnerability_management do
  let(:settings) { table(:application_settings) }
  let!(:application_settings) { settings.create! }

  describe '#up' do
    context 'when ::Gitlab.com? is true' do
      before do
        allow(::Gitlab).to receive(:com?).and_return(true)
      end

      it 'sets the max_number_of_vulnerabilities_per_project limit' do
        expect do
          migrate!
          application_settings.reload
        end.to change { application_settings.max_number_of_vulnerabilities_per_project }.from(nil).to(10000)
      end
    end

    context 'when ::Gitlab.com? is false' do
      before do
        allow(::Gitlab).to receive(:com?).and_return(false)
      end

      it 'does not set the max_number_of_vulnerabilities_per_project limit' do
        expect do
          migrate!
          application_settings.reload
        end.to not_change { application_settings.max_number_of_vulnerabilities_per_project }.from(nil)
      end
    end
  end
end
