# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Analytics::CustomDashboardVersion, feature_category: :custom_dashboards_foundation do
  describe 'associations' do
    it { is_expected.to belong_to(:custom_dashboard).class_name('Analytics::CustomDashboard') }
  end

  describe 'validations' do
    subject(:dashboard_version) { build(:custom_dashboard_version) }

    it { is_expected.to validate_presence_of(:version_number) }
    it { is_expected.to validate_numericality_of(:version_number).only_integer.is_greater_than(0) }
    it { is_expected.to validate_presence_of(:config) }

    context 'when config is not a Hash' do
      it 'is invalid and adds an error' do
        dashboard_version.config = 'not_json'
        expect(dashboard_version).to be_invalid
        expect(dashboard_version.errors[:config]).to include('must be a JSON object')
      end
    end

    context 'when config is a valid Hash' do
      it 'is valid' do
        dashboard_version.config = { 'foo' => 'bar' }
        expect(dashboard_version).to be_valid
      end
    end
  end

  describe 'database integrity' do
    let(:dashboard) { create(:custom_dashboard) }

    it 'requires an associated custom_dashboard' do
      version = build(:custom_dashboard_version, custom_dashboard: nil)

      expect(version).not_to be_valid
      expect(version.errors[:custom_dashboard]).to be_present
    end

    it 'persists with valid attributes' do
      version = described_class.new(
        custom_dashboard: dashboard,
        version_number: 1,
        config: { 'key' => 'value' }
      )

      expect(version).to be_valid
      version.save!
      expect(version.reload.version_number).to eq(1)
    end
  end
end
