# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillPCiPipelineIids, feature_category: :continuous_integration do
  let(:connection) { Ci::ApplicationRecord.connection }
  let(:organizations_table) { table(:organizations, database: :main) }
  let(:namespaces_table) { table(:namespaces, database: :main) }
  let(:projects_table) { table(:projects, database: :main) }
  let(:pipelines_table) { ci_partitioned_table(:p_ci_pipelines) }
  let(:pipeline_iids_table) { table(:p_ci_pipeline_iids, database: :ci) }

  let(:organization) { organizations_table.create!(name: 'organization', path: 'organization') }
  let(:namespace1) { namespaces_table.create!(organization_id: organization.id, name: 'name1', path: 'namespace1') }
  let(:namespace2) { namespaces_table.create!(organization_id: organization.id, name: 'name2', path: 'namespace2') }

  let(:project1) do
    projects_table.create!(
      organization_id: organization.id,
      namespace_id: namespace1.id,
      project_namespace_id: namespace1.id
    )
  end

  let(:project2) do
    projects_table.create!(
      organization_id: organization.id,
      namespace_id: namespace2.id,
      project_namespace_id: namespace2.id
    )
  end

  around do |example|
    connection.execute(<<~SQL)
      CREATE TABLE IF NOT EXISTS "gitlab_partitions_dynamic"."ci_pipelines_100"
        PARTITION OF "p_ci_pipelines" FOR VALUES IN (100);
      CREATE TABLE IF NOT EXISTS "gitlab_partitions_dynamic"."ci_pipelines_101"
        PARTITION OF "p_ci_pipelines" FOR VALUES IN (101);
    SQL

    # Drop the pipeline iid triggers on p_ci_pipelines so that we can set up duplicate iids for testing
    connection.execute(<<~SQL)
      DROP TRIGGER IF EXISTS trigger_ensure_pipeline_iid_uniqueness_before_insert ON p_ci_pipelines;
      DROP TRIGGER IF EXISTS trigger_ensure_pipeline_iid_uniqueness_before_update_iid ON p_ci_pipelines;
      DROP TRIGGER IF EXISTS trigger_cleanup_pipeline_iid_after_delete ON p_ci_pipelines;
    SQL

    example.run

    # Recreate triggers after test
    connection.execute(<<~SQL)
      CREATE TRIGGER trigger_ensure_pipeline_iid_uniqueness_before_insert BEFORE INSERT ON p_ci_pipelines
        FOR EACH ROW EXECUTE FUNCTION ensure_pipeline_iid_uniqueness_before_insert();
      CREATE TRIGGER trigger_ensure_pipeline_iid_uniqueness_before_update_iid BEFORE UPDATE OF iid ON p_ci_pipelines
        FOR EACH ROW EXECUTE FUNCTION ensure_pipeline_iid_uniqueness_before_update_iid();
      CREATE TRIGGER trigger_cleanup_pipeline_iid_after_delete AFTER DELETE ON p_ci_pipelines
        FOR EACH ROW EXECUTE FUNCTION cleanup_pipeline_iid_after_delete();
    SQL
  end

  describe '#perform' do
    before do
      # Data on partition 100
      pipelines_table.create!(project_id: project1.id, partition_id: 100, iid: 1)
      pipelines_table.create!(project_id: project1.id, partition_id: 100, iid: 2)
      pipelines_table.create!(project_id: project1.id, partition_id: 100, iid: nil)
      pipelines_table.create!(project_id: project2.id, partition_id: 100, iid: 1)
      pipelines_table.create!(project_id: project2.id, partition_id: 100, iid: 2)

      # Data on partition 101
      pipelines_table.create!(project_id: project1.id, partition_id: 101, iid: 2) # duplicate
      pipelines_table.create!(project_id: project1.id, partition_id: 101, iid: nil)
      pipelines_table.create!(project_id: project2.id, partition_id: 101, iid: 3)
    end

    it 'copies (project_id, iid) to p_ci_pipeline_iids, ignoring duplicates and null ids' do
      # Ensure initial state
      expect(pipelines_table.pluck(:project_id, :iid))
        .to match_array([
          [project1.id, 1], [project1.id, 2], [project1.id, 2], [project1.id, nil], [project1.id, nil],
          [project2.id, 1], [project2.id, 2], [project2.id, 3]
        ])

      # First perform on partition 100
      expect { perform(migration_attrs(partition_id: 100)) }
        .to change { pipeline_iids_table.pluck(:project_id, :iid) }
        .to match_array([
          [project1.id, 1], [project1.id, 2],
          [project2.id, 1], [project2.id, 2]
        ])

      # Then perform on partition 101
      expect { perform(migration_attrs(partition_id: 101)) }
        .to change { pipeline_iids_table.pluck(:project_id, :iid) }
        .to match_array([
          [project1.id, 1], [project1.id, 2],
          [project2.id, 1], [project2.id, 2], [project2.id, 3]
        ])
    end
  end

  private

  def migration_attrs(partition_id:)
    {
      start_id: pipelines_table.where(partition_id: partition_id).minimum(:id),
      end_id: pipelines_table.where(partition_id: partition_id).maximum(:id),
      batch_table: "gitlab_partitions_dynamic.ci_pipelines_#{partition_id}",
      batch_column: :id,
      sub_batch_size: 2,
      pause_ms: 0,
      connection: connection,
      job_arguments: ['partition_id', partition_id]
    }
  end

  def perform(migration_attrs)
    described_class.new(**migration_attrs).perform
  end
end
