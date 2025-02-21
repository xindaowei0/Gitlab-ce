# frozen_string_literal: true

class AddProjectForeignKeyToCiPipelineArtifactStates < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.9'

  def up
    add_concurrent_foreign_key :ci_pipeline_artifact_states,
      :projects,
      column: :project_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :ci_pipeline_artifact_states, column: :project_id
    end
  end
end
