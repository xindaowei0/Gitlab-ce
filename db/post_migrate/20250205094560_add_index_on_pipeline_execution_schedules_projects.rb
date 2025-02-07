# frozen_string_literal: true

class AddIndexOnPipelineExecutionSchedulesProjects < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!

  TABLE_NAME = :security_pipeline_execution_project_schedules
  INDEX_NAME = 'idx_pipeline_execution_schedules_on_project_id'

  def up
    add_concurrent_index(TABLE_NAME, :project_id, name: INDEX_NAME)
  end

  def down
    remove_concurrent_index_by_name(TABLE_NAME, INDEX_NAME)
  end
end
