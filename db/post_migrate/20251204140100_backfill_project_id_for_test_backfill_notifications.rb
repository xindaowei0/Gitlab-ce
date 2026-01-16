# frozen_string_literal: true

class BackfillProjectIdForTestBackfillNotifications < Gitlab::Database::Migration[2.3]
  milestone '17.8'

  restrict_gitlab_migration gitlab_schema: :gitlab_ci_cell_local

  MIGRATION = 'BackfillProjectIdForTestBackfillNotifications'
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 10000
  SUB_BATCH_SIZE = 500

  def up
    queue_batched_background_migration(
      MIGRATION,
      :test_backfill_notifications,
      :id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :test_backfill_notifications, :id, [])
  end
end
