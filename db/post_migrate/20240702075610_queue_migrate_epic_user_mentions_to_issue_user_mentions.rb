# frozen_string_literal: true

class QueueMigrateEpicUserMentionsToIssueUserMentions < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = 'MigrateEpicUserMentionsToIssueUserMentions'
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 10_000
  SUB_BATCH_SIZE = 50

  def up
    queue_batched_background_migration(
      MIGRATION,
      :epic_user_mentions,
      :id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :epic_user_mentions, :id, [])
  end
end
