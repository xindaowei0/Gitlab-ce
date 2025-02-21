# frozen_string_literal: true

class AddUniqueConstraintPartitionIdToCiPipelineArtifacts < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.9'

  def up
    add_concurrent_index :ci_pipeline_artifacts,
      [:partition_id, :id],
      unique: true,
      name: 'index_ci_pipeline_artifacts_on_partition_id_and_id'
  end

  def down
    remove_concurrent_index_by_name :ci_pipeline_artifacts, 'index_ci_pipeline_artifacts_on_partition_id_and_id'
  end
end
