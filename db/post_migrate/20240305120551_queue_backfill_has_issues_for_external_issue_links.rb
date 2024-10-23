# frozen_string_literal: true

class QueueBackfillHasIssuesForExternalIssueLinks < Gitlab::Database::Migration[2.2]
  milestone '16.10'

  MIGRATION = "BackfillHasIssuesForExternalIssueLinks"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 10_000
  SUB_BATCH_SIZE = 200

  # gitlab_schema changed from gitlab_main to gitlab_sec. Both need to be finalized.
  restrict_gitlab_migration gitlab_schema: :gitlab_sec

  def up
    queue_batched_background_migration(
      MIGRATION,
      :vulnerability_reads,
      :vulnerability_id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :vulnerability_reads, :vulnerability_id, [])
  end
end
