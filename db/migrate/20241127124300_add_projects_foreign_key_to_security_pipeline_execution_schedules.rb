# frozen_string_literal: true

class AddProjectsForeignKeyToSecurityPipelineExecutionSchedules < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key(
      :security_pipeline_execution_schedules,
      :projects,
      column: :project_id,
      on_delete: :cascade,
      null: false,
      index: true
    )
  end

  def down
    with_lock_retries do
      remove_foreign_key :security_pipeline_execution_schedules, column: :project_id
    end
  end
end
