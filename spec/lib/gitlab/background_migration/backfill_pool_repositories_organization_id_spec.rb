# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillPoolRepositoriesOrganizationId,
  feature_category: :source_code_management do
  let(:connection) { ApplicationRecord.connection }

  # Create default organization with ID 1 (this is typically the default organization in GitLab)
  let!(:default_organization) do
    table(:organizations).create!(id: 1, name: 'default', path: 'default')
  end

  let!(:organization) { table(:organizations).create!(name: 'organization', path: 'organization') }
  let!(:organization2) { table(:organizations).create!(name: 'organization2', path: 'organization2') }

  # Create a shard for pool repositories
  let!(:shard) { table(:shards).create!(name: 'default') }

  let!(:group1) do
    table(:namespaces).create!(name: 'group1', path: 'group1', type: 'Group', organization_id: organization.id)
  end

  let!(:group2) do
    table(:namespaces).create!(name: 'group2', path: 'group2', type: 'Group', organization_id: organization2.id)
  end

  # Create project namespaces (these are what project_namespace_id references)
  let!(:project_namespace1) do
    table(:namespaces).create!(
      name: 'project1',
      path: 'project1',
      type: 'Project',
      parent_id: group1.id,
      organization_id: organization.id
    )
  end

  let!(:project_namespace2) do
    table(:namespaces).create!(
      name: 'project2',
      path: 'project2',
      type: 'Project',
      parent_id: group2.id,
      organization_id: organization2.id
    )
  end

  let!(:project1) do
    table(:projects).create!(
      name: 'project1',
      path: 'project1',
      organization_id: organization.id,
      project_namespace_id: project_namespace1.id,
      namespace_id: group1.id
    )
  end

  let!(:project2) do
    table(:projects).create!(
      name: 'project2',
      path: 'project2',
      organization_id: organization2.id,
      project_namespace_id: project_namespace2.id,
      namespace_id: group2.id
    )
  end

  let(:pool_repositories) { table(:pool_repositories) }
  let(:migration_args) do
    {
      start_id: pool_repositories.minimum(:id),
      end_id: pool_repositories.maximum(:id),
      batch_table: :pool_repositories,
      batch_column: :id,
      sub_batch_size: 1,
      pause_ms: 0,
      connection: ApplicationRecord.connection
    }
  end

  before do
    # Temporarily disable the NOT NULL constraint for testing
    connection.execute('ALTER TABLE pool_repositories DROP CONSTRAINT IF EXISTS check_96233d37c0')
  end

  after do
    # Re-enable the constraint after tests
    connection.execute(
      'ALTER TABLE pool_repositories ADD CONSTRAINT check_96233d37c0 CHECK (organization_id IS NOT NULL) NOT VALID'
    )
  end

  describe '#perform' do
    context 'when pool_repository has source_project_id' do
      it 'backfills organization_id from source project' do
        pool_repo = pool_repositories.create!(
          source_project_id: project1.id,
          organization_id: nil,
          disk_path: 'pool/path1',
          state: 'ready',
          shard_id: shard.id
        )

        described_class.new(**migration_args).perform

        pool_repo.reload
        expect(pool_repo.organization_id).to eq(organization.id)
      end
    end

    context 'when pool_repository has no source_project_id but has member projects' do
      it 'backfills organization_id from member projects' do
        pool_repo = pool_repositories.create!(
          source_project_id: nil,
          organization_id: nil,
          disk_path: 'pool/path2',
          state: 'ready',
          shard_id: shard.id
        )

        # Set project2 as a member of the pool
        connection.execute(
          "UPDATE projects SET pool_repository_id = #{pool_repo.id} WHERE id = #{project2.id}"
        )

        described_class.new(**migration_args).perform

        pool_repo.reload
        expect(pool_repo.organization_id).to eq(organization2.id)
      end
    end

    context 'when pool_repository has no source_project_id and no member projects' do
      it 'backfills organization_id with default value 1' do
        pool_repo = pool_repositories.create!(
          source_project_id: nil,
          organization_id: nil,
          disk_path: 'pool/path3',
          state: 'ready',
          shard_id: shard.id
        )

        described_class.new(**migration_args).perform

        pool_repo.reload
        expect(pool_repo.organization_id).to eq(1)
      end
    end

    context 'when pool_repository already has organization_id' do
      it 'does not change existing organization_id' do
        pool_repo = pool_repositories.create!(
          source_project_id: project1.id,
          organization_id: organization2.id,
          disk_path: 'pool/path4',
          state: 'ready',
          shard_id: shard.id
        )

        described_class.new(**migration_args).perform

        pool_repo.reload
        expect(pool_repo.organization_id).to eq(organization2.id)
      end
    end

    context 'with mixed scenarios' do
      it 'handles all cases correctly in priority order' do
        # Case 1b: Has source_project_id
        pool_repo1 = pool_repositories.create!(
          source_project_id: project1.id,
          organization_id: nil,
          disk_path: 'pool/path5',
          state: 'ready',
          shard_id: shard.id
        )

        # Case 2: No source_project_id but has member projects
        pool_repo2 = pool_repositories.create!(
          source_project_id: nil,
          organization_id: nil,
          disk_path: 'pool/path6',
          state: 'ready',
          shard_id: shard.id
        )
        connection.execute(
          "UPDATE projects SET pool_repository_id = #{pool_repo2.id} WHERE id = #{project2.id}"
        )

        # Case 3: No source_project_id and no member projects
        pool_repo3 = pool_repositories.create!(
          source_project_id: nil,
          organization_id: nil,
          disk_path: 'pool/path7',
          state: 'ready',
          shard_id: shard.id
        )

        described_class.new(**migration_args).perform

        pool_repo1.reload
        pool_repo2.reload
        pool_repo3.reload

        expect(pool_repo1.organization_id).to eq(organization.id)
        expect(pool_repo2.organization_id).to eq(organization2.id)
        expect(pool_repo3.organization_id).to eq(1)
      end
    end
  end
end
