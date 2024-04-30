# frozen_string_literal: true

require 'spec_helper'
require_migration!

RSpec.describe BackfillDeploymentApprovalData,
  feature_category: :environment_management do
  let(:peas) { table(:protected_environment_approval_rules) }

  let(:namespace) { table(:namespaces).create!(name: 'name', path: 'path') }

  let(:project) do
    table(:projects).create!(
      name: 'My project name', description: 'My description',
      namespace_id: namespace.id, project_namespace_id: namespace.id
    )
  end

  it 'migrates successfully' do
    table(:protected_environments).create!(
      id: 1,
      project_id: project.id,
      name: 'with_non_zero_count',
      required_approval_count: 1
    )

    table(:protected_environments).create!(
      id: 2,
      project_id: project.id,
      name: 'with_zero_count',
      required_approval_count: 0
    )

    expect(peas.count).to eq(0)

    migrate!

    expect(peas.count).to eq(1)
  end
end
