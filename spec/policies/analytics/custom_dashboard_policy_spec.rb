# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Analytics::CustomDashboardPolicy, feature_category: :custom_dashboards_foundation do
  let_it_be(:user) { create(:user) }
  let_it_be(:organization) { create(:organization) }
  let_it_be(:dashboard) { create(:custom_dashboard, organization: organization) }

  subject(:policy) { described_class.new(user, dashboard) }

  describe 'read_custom_dashboard' do
    it { is_expected.to be_allowed(:read_custom_dashboard) }

    context 'when user is an organization member' do
      before do
        create(:organization_user, organization: organization, user: user)
      end

      it { is_expected.to be_allowed(:read_custom_dashboard) }
    end

    context 'when user is an organization admin' do
      before do
        create(:organization_user, organization: organization, user: user, access_level: Gitlab::Access::OWNER)
      end

      it { is_expected.to be_allowed(:read_custom_dashboard) }
    end

    context 'when user has no membership' do
      it { is_expected.to be_allowed(:read_custom_dashboard) }
    end
  end
end
