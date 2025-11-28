# frozen_string_literal: true

require 'spec_helper'

require_migration!

RSpec.describe BackfillBulkImportBatchTrackersShardingKeys, feature_category: :importers do
  let(:organizations) { table(:organizations) }
  let(:namespaces) { table(:namespaces) }
  let(:projects) { table(:projects) }
  let(:bulk_import_entities) { table(:bulk_import_entities) }
  let(:bulk_imports) { table(:bulk_imports) }
  let(:bulk_import_trackers) { table(:bulk_import_trackers) }
  let(:bulk_import_batch_trackers) { table(:bulk_import_batch_trackers) }
  let(:users) { table(:users) }

  let!(:organization) { organizations.create!(id: 1, name: 'Default', path: 'default') }
  let!(:group) { namespaces.create!(name: 'group1', path: 'group1', type: 'Group', organization_id: organization.id) }
  let!(:project_namespace) do
    namespaces.create!(
      name: 'project1',
      path: 'project1',
      type: 'Project',
      organization_id: organization.id,
      parent_id: group.id
    )
  end

  let!(:project) do
    projects.create!(
      name: 'project1',
      path: 'project1',
      organization_id: organization.id,
      namespace_id: group.id,
      project_namespace_id: project_namespace.id
    )
  end

  let!(:user) do
    users.create!(
      username: 'test_user',
      email: 'test@example.com',
      projects_limit: 10,
      organization_id: organization.id
    )
  end

  let!(:bulk_import) do
    bulk_imports.create!(
      user_id: user.id,
      source_type: 'gitlab',
      status: 0,
      organization_id: organization.id
    )
  end

  let!(:group_entity) do
    bulk_import_entities.create!(
      bulk_import_id: bulk_import.id,
      source_type: 'group_entity',
      source_full_path: 'source_group',
      destination_name: 'group1',
      destination_namespace: '',
      namespace_id: group.id,
      status: 0
    )
  end

  let!(:project_entity) do
    bulk_import_entities.create!(
      bulk_import_id: bulk_import.id,
      source_type: 'project_entity',
      source_full_path: 'source_project',
      destination_name: 'project1',
      destination_namespace: 'group1',
      project_id: project.id,
      status: 0
    )
  end

  let!(:group_tracker) do
    bulk_import_trackers.create!(
      bulk_import_entity_id: group_entity.id,
      relation: 'labels',
      stage: 0,
      namespace_id: group.id
    )
  end

  let!(:project_tracker) do
    bulk_import_trackers.create!(
      bulk_import_entity_id: project_entity.id,
      relation: 'issues',
      stage: 0,
      project_id: project.id
    )
  end

  let!(:batch_tracker_to_backfill_group) do
    bulk_import_batch_trackers.create!(
      tracker_id: group_tracker.id,
      batch_number: 1
    )
  end

  let!(:batch_tracker_to_backfill_project) do
    bulk_import_batch_trackers.create!(
      tracker_id: project_tracker.id,
      batch_number: 1
    )
  end

  let!(:batch_tracker_already_valid) do
    bulk_import_batch_trackers.create!(
      tracker_id: group_tracker.id,
      batch_number: 2,
      namespace_id: group.id
    )
  end

  def drop_constraint_and_trigger
    ApplicationRecord.connection.execute(
      <<~SQL
        DROP TRIGGER IF EXISTS trigger_bulk_import_batch_trackers_sharding_key ON bulk_import_batch_trackers;

        ALTER TABLE bulk_import_batch_trackers DROP CONSTRAINT IF EXISTS check_13004cd9a8;
      SQL
    )
  end

  def recreate_constraint_and_trigger
    ApplicationRecord.connection.execute(
      <<~SQL
        DROP TRIGGER IF EXISTS trigger_bulk_import_batch_trackers_sharding_key ON bulk_import_batch_trackers;
        ALTER TABLE bulk_import_batch_trackers DROP CONSTRAINT IF EXISTS check_13004cd9a8;

        ALTER TABLE bulk_import_batch_trackers
          ADD CONSTRAINT check_13004cd9a8 CHECK ((num_nonnulls(namespace_id, organization_id, project_id) = 1));

        CREATE TRIGGER trigger_bulk_import_batch_trackers_sharding_key BEFORE INSERT OR UPDATE
          ON bulk_import_batch_trackers FOR EACH ROW EXECUTE FUNCTION bulk_import_batch_trackers_sharding_key();
      SQL
    )
  end

  before do
    drop_constraint_and_trigger
  end

  after do
    recreate_constraint_and_trigger
  end

  describe "#up" do
    it 'backfills sharding keys for batch trackers from their parent trackers' do
      expect(batch_tracker_to_backfill_group.namespace_id).to be_nil
      expect(batch_tracker_to_backfill_group.organization_id).to be_nil
      expect(batch_tracker_to_backfill_group.project_id).to be_nil

      expect(batch_tracker_to_backfill_project.namespace_id).to be_nil
      expect(batch_tracker_to_backfill_project.organization_id).to be_nil
      expect(batch_tracker_to_backfill_project.project_id).to be_nil

      expect(batch_tracker_already_valid.namespace_id).to eq(group.id)
      expect(batch_tracker_already_valid.organization_id).to be_nil
      expect(batch_tracker_already_valid.project_id).to be_nil

      migrate!

      expect(batch_tracker_to_backfill_group.reload.namespace_id).to eq(group.id)
      expect(batch_tracker_to_backfill_group.reload.organization_id).to be_nil
      expect(batch_tracker_to_backfill_group.reload.project_id).to be_nil

      expect(batch_tracker_to_backfill_project.reload.namespace_id).to be_nil
      expect(batch_tracker_to_backfill_project.reload.organization_id).to be_nil
      expect(batch_tracker_to_backfill_project.reload.project_id).to eq(project.id)

      expect(batch_tracker_already_valid.reload.namespace_id).to eq(group.id)
      expect(batch_tracker_already_valid.reload.organization_id).to be_nil
      expect(batch_tracker_already_valid.reload.project_id).to be_nil
    end
  end
end
