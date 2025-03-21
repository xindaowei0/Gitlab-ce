# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on when/how to queue batched background migrations

class QueueClearStaleAdherenceRecords < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  # Select the applicable gitlab schema for your batched background migration
  restrict_gitlab_migration # gitlab_schema: :gitlab_main / :gitlab_ci / :gitlab_main_clusterwide / ...

  MIGRATION = "ClearStaleAdherenceRecords"
  BATCH_SIZE = 500
  SUB_BATCH_SIZE = 100

  def up
    # If you are requeueing an already executed migration, you need to delete the prior batched migration record
    # for the new enqueue to be executed, else, you can delete this line.
    # delete_batched_background_migration(MIGRATION, :project_compliance_standards_adherence, :project_id, [])

    queue_batched_background_migration(
      MIGRATION,
      :project_compliance_standards_adherence,
      :project_id,
      batch_class_name: 'LooseIndexScanBatchingStrategy', # Override the default batching strategy
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :project_compliance_standards_adherence, :project_id, [])
  end
end
