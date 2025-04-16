# frozen_string_literal: true

class FinalizeHkBackfillProjectIdForProjectsWithPipelineVariables < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  def up
    ensure_batched_background_migration_is_finished(
      job_class_name: 'BackfillProjectIdForProjectsWithPipelineVariables',
      table_name: :p_ci_pipeline_variables,
      column_name: :project_id,
      job_arguments: [],
      finalize: true
    )
  end

  def down; end
end
