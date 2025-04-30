# frozen_string_literal: true

class QueueBackfillProjectIdForProjectsWithPipelineVariables < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  MIGRATION = "BackfillProjectIdForProjectsWithPipelineVariables"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  def up
    # no-op
    # Requeued by URL
  end

  def down
    # no-op
    # Requeued by URL
  end
end
