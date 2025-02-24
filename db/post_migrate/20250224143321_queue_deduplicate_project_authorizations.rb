# frozen_string_literal: true

class QueueDeduplicateProjectAuthorizations < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  MIGRATION = 'DeduplicateProjectAuthorizations'
  STRATEGY = 'PrimaryKeyBatchingStrategy'
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100
  TABLE_NAME = 'project_authorizations'

  def up
    return if Gitlab.com_except_jh?
    return unless max_cursor # no rows in project_authorizations?

    Gitlab::Database::BackgroundMigration::BatchedMigration.create!(
      gitlab_schema: :gitlab_main_cell,
      job_class_name: MIGRATION,
      job_arguments: [],
      table_name: TABLE_NAME.to_sym,
      column_name: :id,
      min_cursor: [0, 0, 0],
      max_cursor: max_cursor,
      interval: DELAY_INTERVAL,
      pause_ms: 100,
      batch_class_name: STRATEGY,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE,
      status_event: :execute)
  end

  def down
    return if Gitlab.com_except_jh?
    return unless max_cursor # no rows in project_authorizations?

    delete_batched_background_migration(MIGRATION, TABLE_NAME.to_sym, :id, [])
  end

  private

  def max_cursor
    @max_cursor ||= define_batchable_model(TABLE_NAME)
                      .order(user_id: :desc, project_id: :desc, access_level: :desc)
                      .pick(:user_id, :project_id, :access_level)
  end
end
