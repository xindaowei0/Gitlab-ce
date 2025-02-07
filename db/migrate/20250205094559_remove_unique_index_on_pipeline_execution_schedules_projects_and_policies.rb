# frozen_string_literal: true

class RemoveUniqueIndexOnPipelineExecutionSchedulesProjectsAndPolicies < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!

  TABLE_NAME = :security_pipeline_execution_project_schedules
  INDEX_NAME = "uniq_idx_pipeline_execution_schedules_projects_and_policies"

  def up
    remove_concurrent_index_by_name(TABLE_NAME, INDEX_NAME)
  end

  def down
    add_concurrent_index(TABLE_NAME, %w[project_id security_policy_id], unique: true, name: INDEX_NAME)
  end
end
