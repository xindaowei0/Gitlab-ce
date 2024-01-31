# frozen_string_literal: true

class QueueBackfillUsersColorModeId < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '16.9'

  MIGRATION = "BackfillUsersColorModeId"
  DELAY_INTERVAL = 2.minutes
  TABLE_NAME = :users
  BATCH_COLUMN = :id
  BATCH_SIZE = 3_000
  SUB_BATCH_SIZE = 200
  MAX_BATCH_SIZE = 10_000

  def up
    queue_batched_background_migration(
      MIGRATION,
      TABLE_NAME,
      BATCH_COLUMN,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, TABLE_NAME, BATCH_COLUMN, [])
  end
end
