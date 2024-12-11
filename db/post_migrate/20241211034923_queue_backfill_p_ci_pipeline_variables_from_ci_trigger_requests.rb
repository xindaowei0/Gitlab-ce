# frozen_string_literal: true

class QueueBackfillPCiPipelineVariablesFromCiTriggerRequests < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  MIGRATION = "BackfillPCiPipelineVariablesFromCiTriggerRequests"
  TABLE = :ci_trigger_requests
  COLUMN = :id
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  def up
    queue_batched_background_migration(
      MIGRATION,
      TABLE,
      COLUMN,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, TABLE, COLUMN, [])
  end
end
