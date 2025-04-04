# frozen_string_literal: true

class QueueBackfillListsShardingKey < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = "BackfillListsShardingKey"
  BATCH_SIZE = 10000
  SUB_BATCH_SIZE = 100

  def up
    # If you are requeueing an already executed migration, you need to delete the prior batched migration record
    # for the new enqueue to be executed, else, you can delete this line.
    # delete_batched_background_migration(MIGRATION, :lists, :id, [])

    queue_batched_background_migration(
      MIGRATION,
      :lists,
      :id,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :lists, :id, [])
  end
end
