# frozen_string_literal: true

class QueueDeleteCiFinishedBuildChSyncEventsWithNullProjectIdMigration < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  MIGRATION = "DeleteCiFinishedBuildChSyncEventsWithNullProjectId"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  def up
    queue_batched_background_migration(
      MIGRATION,
      :p_ci_finished_build_ch_sync_events,
      :build_id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE,
      gitlab_schema: :gitlab_ci
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :p_ci_finished_build_ch_sync_events, :build_id, [])
  end
end
