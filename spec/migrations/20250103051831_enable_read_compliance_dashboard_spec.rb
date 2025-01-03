# frozen_string_literal: true

require 'spec_helper'

require_migration!

RSpec.describe EnableReadComplianceDashboard, feature_category: :permissions do
  let(:migration) { described_class.new }

  let(:member_roles) { table(:member_roles) }

  let!(:member_role_1) { member_roles.create!(name: 'Custom role 1', base_access_level: 10, permissions: {"admin_compliance_framework": true}) }
  let!(:member_role_2) { member_roles.create!(name: 'Custom role 2', base_access_level: 10, permissions: {"admin_compliance_framework": false}) }
  let!(:member_role_3) { member_roles.create!(name: 'Custom role 3', base_access_level: 10, permissions: {"read_code": true, "admin_compliance_framework": true}) }
 
  describe '#up' do
    it 'x', :aggregate_failures do
      migration.up

      expect(member_role_1.reload.permissions).to include("read_compliance_dashboard" => true)
      expect(member_role_2.reload.permissions).not_to include("read_compliance_dashboard" => true)
      expect(member_role_3.reload.permissions).to include("read_compliance_dashboard" => true)

      migration.down
      migration.up

      expect(member_role_1.reload.permissions).to include("read_compliance_dashboard" => true)
      expect(member_role_2.reload.permissions).not_to include("read_compliance_dashboard" => true)
      expect(member_role_3.reload.permissions).to include("read_compliance_dashboard" => true)
    end
  end
end
