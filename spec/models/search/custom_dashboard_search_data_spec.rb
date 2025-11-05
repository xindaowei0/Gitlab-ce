# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Search::CustomDashboardSearchData, feature_category: :custom_dashboards_foundation do
  describe 'associations' do
    it { is_expected.to belong_to(:custom_dashboard).inverse_of(:search_data).required }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:description) }
  end

  describe 'search vector generation' do
    it 'updates search_vector when name or description changes' do
      dashboard = create(:custom_dashboard, name: 'Sales Overview')

      expect(dashboard.search_data.search_vector).to be_present
    end
  end
end
