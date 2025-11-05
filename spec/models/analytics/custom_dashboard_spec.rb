# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Analytics::CustomDashboard, feature_category: :custom_dashboards_foundation do
  let(:user) { create(:user) }
  let(:namespace) { create(:namespace) }
  let(:project) { create(:project) }
  let(:organization) { create(:organization) }

  describe 'associations' do
    it { is_expected.to belong_to(:namespace).optional }
    it { is_expected.to belong_to(:project).optional }
    it { is_expected.to belong_to(:organization).optional }
    it { is_expected.to belong_to(:created_by).class_name('User') }
    it { is_expected.to belong_to(:updated_by).class_name('User').optional }
    it { is_expected.to have_one(:search_data).dependent(:destroy) }
    it { is_expected.to have_many(:custom_dashboard_versions).class_name('Analytics::CustomDashboardVersion') }
  end

  describe 'validations' do
    subject { build(:custom_dashboard, created_by: user, name: 'Dashboard', config: {}) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(255) }
    it { is_expected.to validate_length_of(:description).is_at_most(2048) }
    it { is_expected.to validate_presence_of(:config) }

    it 'validates config is a JSON object' do
      dashboard = build(:custom_dashboard, created_by: user, config: 'not a hash')
      expect(dashboard).not_to be_valid
      expect(dashboard.errors[:config]).to include('must be a JSON object')
    end
  end

  describe 'scopes' do
    let!(:system_dashboard) { create(:custom_dashboard, :system, created_by: user) }
    let!(:non_system_dashboard) { create(:custom_dashboard, :non_system, created_by: user) }

    it 'returns system dashboards' do
      expect(described_class.system_dashboards).to include(system_dashboard)
      expect(described_class.system_dashboards).not_to include(non_system_dashboard)
    end

    it 'returns non-system dashboards' do
      expect(described_class.non_system_dashboards).to include(non_system_dashboard)
      expect(described_class.non_system_dashboards).not_to include(system_dashboard)
    end
  end

  describe 'callbacks' do
    it 'creates a search data row after create' do
      dashboard = create(:custom_dashboard, created_by: user)
      dashboard.reload

      expect(Search::CustomDashboardSearchData.find_by(custom_dashboard_id: dashboard.id)).to be_present
    end

    it 'creates a new version when config changes' do
      dashboard = create(:custom_dashboard, created_by: user, config: { widgets: [] })
      expect { dashboard.update!(config: { widgets: ['chart'] }) }.to change {
        dashboard.custom_dashboard_versions.count
      }.by(1)

      version = dashboard.custom_dashboard_versions.last
      expect(version.version_number).to eq(dashboard.custom_dashboard_versions.count)
      expect(version.config).to eq({ 'widgets' => ['chart'] })
    end

    it 'does not create a version if config did not change' do
      dashboard = create(:custom_dashboard, created_by: user, config: { widgets: [] })
      expect { dashboard.update!(name: 'Updated Name') }.not_to change { dashboard.custom_dashboard_versions.count }
    end
  end
end
