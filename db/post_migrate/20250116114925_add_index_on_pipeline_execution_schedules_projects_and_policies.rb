# frozen_string_literal: true

class AddIndexOnPipelineExecutionSchedulesProjectsAndPolicies < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!

  INDEX_NAME = 'idx_pipeline_execution_schedules_projects_and_policies'

  def up
    add_concurrent_index(
      :security_pipeline_execution_project_schedules,
      [:project_id, :security_policy_id],
      name: INDEX_NAME)
  end

  def down
    remove_concurrent_index_by_name(:security_pipeline_execution_project_schedules, INDEX_NAME)
  end
end
