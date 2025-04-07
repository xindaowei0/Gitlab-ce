# frozen_string_literal: true

class QueueBackfillAnalyzerProjectStatuses < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  restrict_gitlab_migration gitlab_schema: :gitlab_sec

  MIGRATION = "BackfillAnalyzerProjectStatuses"
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100
  DELAY_INTERVAL = 60.seconds

  def up
    queue_batched_background_migration(
      MIGRATION,
      :vulnerability_statistics,
      :project_id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :vulnerability_statistics, :project_id, [])
  end
end
