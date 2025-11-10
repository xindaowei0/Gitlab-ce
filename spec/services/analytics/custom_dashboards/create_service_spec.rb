# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Analytics::CustomDashboards::CreateService, feature_category: :custom_dashboards_foundation do
  let_it_be(:user) { create(:user) }
  let_it_be(:organization) { create(:organization) }

  let(:params) do
    {
      organization_id: organization.id,
      name: "Revenue Dashboard",
      description: "Tracks KPIs",
      config: { layout: "grid", widgets: [] }
    }
  end

  subject(:service) { described_class.new(current_user: user, params: params) }

  describe '#execute' do
    context 'with valid params' do
      it 'creates a dashboard and returns a success response' do
        expect { service.execute }.to change { Analytics::CustomDashboard.count }.by(1)

        response = service.execute
        dashboard = response.payload[:dashboard]

        expect(response).to be_success
        expect(dashboard.name).to eq("Revenue Dashboard")
        expect(dashboard.description).to eq("Tracks KPIs")
        expect(dashboard.organization_id).to eq(organization.id)
        expect(dashboard.created_by_id).to eq(user.id)
        expect(dashboard.updated_by_id).to eq(user.id)
      end
    end

    context 'with invalid params' do
      before do
        params[:name] = nil
      end

      it 'does not create a dashboard and returns an error response' do
        expect { service.execute }.not_to change { Analytics::CustomDashboard.count }

        response = service.execute

        expect(response).to be_error
        expect(response.message).to match(/Name can't be blank/i)
        expect(response.payload[:errors]).to include("Name can't be blank")
      end
    end
  end
end
