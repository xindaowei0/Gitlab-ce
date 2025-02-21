# frozen_string_literal: true

class AddForeignKeyToCiPipelineArtifactStatesArtifactIdAndPartitionId < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.9'

  def up
    add_concurrent_foreign_key :ci_pipeline_artifact_states,
      :ci_pipeline_artifacts,
      column: [:partition_id, :pipeline_artifact_id],
      target_column: [:partition_id, :id],
      on_delete: :cascade,
      on_update: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :ci_pipeline_artifact_states, column: [:partition_id, :pipeline_artifact_id]
    end
  end
end
