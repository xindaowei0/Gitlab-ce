# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe FixAddOnNameInconsistencyUnderSubscriptionUserAddOnAssignmentVersions, feature_category: :seat_cost_management do
  let!(:versions) { table(:subscription_user_add_on_assignment_versions) }
  let!(:namespaces) { table(:namespaces) }
  let!(:users) { table(:users) }
  let!(:add_on_purchases) { table(:subscription_add_on_purchases) }
  let!(:add_ons) { table(:subscription_add_ons) }
  let!(:organizations) { table(:organizations) }

  let!(:organization) { organizations.create!(name: 'test-org', path: 'test-org') }
  let!(:namespace) { namespaces.create!(name: 'test', path: 'test', type: 'Group', organization_id: organization.id) }
  let!(:user) { users.create!(email: 'test@example.com', projects_limit: 10, organization_id: organization.id) }
  let!(:add_on) { add_ons.create!(name: 1, description: 'code suggestions') }
  let!(:add_on_purchase) do
    add_on_purchases.create!(
      subscription_add_on_id: add_on.id,
      namespace_id: namespace.id,
      organization_id: organization.id,
      quantity: 10,
      expires_on: 1.year.from_now,
      purchase_xid: 'A-123',
      started_at: Time.current
    )
  end

  describe '#up' do
    it 'converts numeric add_on_name values to their string equivalents' do
      version_1 = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: '1'
      )
      version_2 = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: '2'
      )
      version_3 = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: '3'
      )
      version_4 = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: '4'
      )
      version_5 = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: '5'
      )
      version_6 = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: '6'
      )
      # Create a version with already correct string value
      version_string = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: 'code_suggestions'
      )

      migrate!

      expect(version_1.reload.add_on_name).to eq('code_suggestions')
      expect(version_2.reload.add_on_name).to eq('product_analytics')
      expect(version_3.reload.add_on_name).to eq('duo_enterprise')
      expect(version_4.reload.add_on_name).to eq('duo_amazon_q')
      expect(version_5.reload.add_on_name).to eq('duo_core')
      expect(version_6.reload.add_on_name).to eq('duo_self_hosted')
      expect(version_string.reload.add_on_name).to eq('code_suggestions')
    end

    it 'does not modify records with non-numeric add_on_name values' do
      version = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: 'custom_value'
      )

      migrate!

      expect(version.reload.add_on_name).to eq('custom_value')
    end

    it 'handles empty table gracefully' do
      expect { migrate! }.not_to raise_error
    end
  end

  describe '#down' do
    it 'is a no-op' do
      version = versions.create!(
        purchase_id: add_on_purchase.id,
        namespace_path: "#{organization.id}/",
        user_id: user.id,
        organization_id: organization.id,
        item_type: 'GitlabSubscriptions::UserAddOnAssignment',
        event: 'create',
        add_on_name: 'code_suggestions'
      )

      migrate!
      schema_migrate_down!

      expect(version.reload.add_on_name).to eq('code_suggestions')
    end
  end
end
