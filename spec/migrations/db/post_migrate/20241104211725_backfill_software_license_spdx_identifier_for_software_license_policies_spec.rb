# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe BackfillSoftwareLicenseSpdxIdentifierForSoftwareLicensePolicies, migration: :gitlab_main, feature_category: :security_policy_management do
  let(:software_licenses_table) { table(:software_licenses) }
  let(:software_license_policies_table) { table(:software_license_policies) }
  let(:projects_table) { table(:projects) }
  let(:namespace_table) { table(:namespaces) }

  describe '#up' do
    let!(:namespace) { namespace_table.create!(name: 'namespace', path: 'namespace') }
    let!(:project) { projects_table.create!(namespace_id: namespace.id, project_namespace_id: namespace.id) }
    let!(:mit_software_licenses) { software_licenses_table.create!(name: 'MIT License', spdx_identifier: 'MIT') }
    let!(:software_license_policy) do
      software_license_policies_table.create!(project_id: project.id,
        software_license_id: mit_software_licenses.id)
    end

    it 'backfill the spdx_identifier' do
      expect(software_license_policies_table.last.software_license_spdx_identifier).to be_nil

      migrate!

      software_license_policy = software_license_policies_table.last
      expect(software_license_policy.software_license_spdx_identifier).to eq(mit_software_licenses.spdx_identifier)
    end
  end
end
