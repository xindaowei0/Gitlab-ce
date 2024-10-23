# frozen_string_literal: true

class RequeueBackfillFindingIdInVulnerabilities3 < Gitlab::Database::Migration[2.2]
  milestone '16.7'

  MIGRATION = "BackfillFindingIdInVulnerabilities"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  # Schema changed from gitlab_main to gitlab_sec. Both need to be finalized.
  restrict_gitlab_migration gitlab_schema: :gitlab_sec

  def up
    delete_batched_background_migration(
      MIGRATION,
      :vulnerabilities,
      :id,
      []
    )

    queue_batched_background_migration(
      MIGRATION,
      :vulnerabilities,
      :id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :vulnerabilities, :id, [])
  end
end
