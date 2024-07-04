# frozen_string_literal: true

class QueueDeduplicateLfsObjectsProjects < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  MIGRATION = 'DeduplicateLfsObjectsProjects'
  TABLE_NAME = :lfs_objects_projects
  DELAY_INTERVAL = 100
  BATCH_CLASS_NAME = 'LooseIndexScanBatchingStrategy'
  BATCH_SIZE = 15_000
  SUB_BATCH_SIZE = 1_500

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    queue_batched_background_migration(
      MIGRATION,
      TABLE_NAME,
      :project_id,
      job_interval: DELAY_INTERVAL,
      batch_class_name: BATCH_CLASS_NAME,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, TABLE_NAME, :project_id, [])
  end
end
