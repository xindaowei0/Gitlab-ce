# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillOrganizationIdOnPoolRepositories, feature_category: :source_code_management do
  let(:pool_repositories_table) { table(:pool_repositories) }
  let(:namespaces_table) { table(:namespaces) }
  let(:organizations_table) { table(:organizations) }
  let(:projects_table) { table(:projects) }
  let(:shards_table) { table(:shards) }

  let(:default_organization) { organizations_table.create!(name: "Organization", path: "organization") }
  let(:shard) { shards_table.create!(name: "default") }
  let(:namespace) { namespaces_table.create!(name: 'Test', path: 'test', organization_id: default_organization.id) }

  let(:args) do
    min, max = pool_repositories_table.pick('MIN(id)', 'MAX(id)')

    {
      start_id: min,
      end_id: max,
      batch_table: 'pool_repositories',
      batch_column: 'id',
      sub_batch_size: 1,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    }
  end

  subject(:perform_migration) { described_class.new(**args).perform }

  context 'when source project exists' do
    let(:another_organization) { organizations_table.create!(name: "Another", path: "another") }
    let(:another_namespace) do
      namespaces_table.create!(name: 'Test 2', path: 'test-2', organization_id: another_organization.id)
    end

    let(:project) do
      projects_table.create!(
        name: 'project',
        path: 'project',
        namespace_id: another_namespace.id,
        project_namespace_id: another_namespace.id,
        organization_id: another_organization.id
      )
    end

    let(:pool_repository) { pool_repositories_table.create!(shard_id: shard.id, source_project_id: project.id) }

    it 'updates the organization_id with the organization_id of the source project' do
      expect { perform_migration }.to change {
        pool_repository.reload.organization_id
      }.from(nil).to(project.organization_id)
    end
  end

  context 'when source project is deleted' do
    let(:pool_repository) { pool_repositories_table.create!(shard_id: shard.id, source_project_id: nil) }

    it 'updates the organization_id with the default organization id' do
      expect { perform_migration }.to change {
        pool_repository.reload.organization_id
      }.from(nil).to(default_organization.id)
    end
  end
end
