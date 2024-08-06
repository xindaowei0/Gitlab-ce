# frozen_string_literal: true

class RequeueNullifyOrganizationIdForSnippets < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = "NullifyOrganizationIdForSnippets"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 500
  SUB_BATCH_SIZE = 50

  def up
    delete_batched_background_migration(MIGRATION, :snippets, :id, [])

    queue_batched_background_migration(
      MIGRATION,
      :snippets,
      :id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :snippets, :id, [])
  end
end
