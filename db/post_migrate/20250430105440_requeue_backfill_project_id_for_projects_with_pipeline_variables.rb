# frozen_string_literal: true

class RequeueBackfillProjectIdForProjectsWithPipelineVariables < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  MIGRATION = "BackfillProjectIdForProjectsWithPipelineVariables"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 10
  SUB_BATCH_SIZE = 10

  def up
    Gitlab::Database::QueryAnalyzers::Base.suppress_schema_issues_for_decomposed_tables do
      # Clear previous background migration execution from QueueBackfillProjectIdForProjectsWithPipelineVariables
      delete_batched_background_migration(MIGRATION, :p_ci_pipeline_variables, :id, [])

      queue_batched_background_migration(
        MIGRATION,
        :p_ci_pipeline_variables,
        :project_id,
        batch_size: BATCH_SIZE,
        batch_class_name: 'LooseIndexScanBatchingStrategy',
        sub_batch_size: SUB_BATCH_SIZE
      )
    end
  end

  def down
    Gitlab::Database::QueryAnalyzers::Base.suppress_schema_issues_for_decomposed_tables do
      delete_batched_background_migration(MIGRATION, :p_ci_pipeline_variables, :project_id, [])
    end
  end
end
