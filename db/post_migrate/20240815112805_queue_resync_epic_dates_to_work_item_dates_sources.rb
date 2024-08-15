# frozen_string_literal: true

class QueueResyncEpicDatesToWorkItemDatesSources < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  # Select the applicable gitlab schema for your batched background migration
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = "ResyncEpicDatesToWorkItemDatesSource"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 500
  SUB_BATCH_SIZE = 50

  def up
    # If you are requeueing an already executed migration, you need to delete the prior batched migration record
    # for the new enqueue to be executed, else, you can delete this line.
    # delete_batched_background_migration(MIGRATION, :epics, :id, [])

    queue_batched_background_migration(
      MIGRATION,
      :epics,
      :id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :epics, :id, [])
  end
end
