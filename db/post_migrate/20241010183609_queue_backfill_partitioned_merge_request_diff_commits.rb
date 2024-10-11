# frozen_string_literal: true

class QueueBackfillPartitionedMergeRequestDiffCommits < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = 'BackfillPartitionedMergeRequestDiffCommits'
  STRATEGY = 'MergeRequestDiffBatchingStrategy'
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  def up
    (max_id, max_order) = define_batchable_model('merge_request_diff_commits')
                            .order(merge_request_diff_id: :desc, relative_order: :desc)
                            .pick(:merge_request_diff_id, :relative_order)

    max_id ||= 0
    max_order ||= 0

    batched_migration = Gitlab::Database::BackgroundMigration::BatchedMigration.new(
      gitlab_schema: :gitlab_main,
      job_class_name: MIGRATION,
      job_arguments: [],
      table_name: :merge_request_diff_commits,
      column_name: :merge_request_diff_id,
      min_value: 1,
      max_value: 1,
      min_cursor: Gitlab::Database::Cursor.new(merge_request_diff_id: 0, relative_order: 0),
      max_cursor: Gitlab::Database::Cursor.new(merge_request_diff_id: max_id, relative_order: max_order),
      interval: DELAY_INTERVAL,
      pause_ms: 100,
      batch_class_name: STRATEGY,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE,
      status_event: :execute
    )

    batched_migration.save!
  end

  def down
    delete_batched_background_migration(MIGRATION, :merge_request_diff_commits, :merge_request_diff_id, [])
  end
end
