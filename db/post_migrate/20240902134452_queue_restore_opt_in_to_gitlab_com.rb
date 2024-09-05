# frozen_string_literal: true

class QueueRestoreOptInToGitlabCom < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  # https://gitlab.com/gitlab-com/gl-infra/production/-/issues/18367
  TEMPORARY_TABLE_NAME = 'temp_user_details_issue18240'
  MIGRATION = "RestoreOptInToGitlabCom"
  DELAY_INTERVAL = 2.minutes
  TABLE_NAME = :user_details
  BATCH_COLUMN = :user_id
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100
  GITLAB_OPTIMIZED_BATCH_SIZE = 75_000
  GITLAB_OPTIMIZED_SUB_BATCH_SIZE = 250

  def up
    queue_batched_background_migration(
      MIGRATION,
      TABLE_NAME,
      BATCH_COLUMN,
      TEMPORARY_TABLE_NAME,
      job_interval: DELAY_INTERVAL,
      **batch_sizes
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, TABLE_NAME, BATCH_COLUMN, [TEMPORARY_TABLE_NAME])
  end

  private

  def batch_sizes
    if Gitlab.com_except_jh?
      {
        batch_size: GITLAB_OPTIMIZED_BATCH_SIZE,
        sub_batch_size: GITLAB_OPTIMIZED_SUB_BATCH_SIZE
      }
    else
      {
        batch_size: BATCH_SIZE,
        sub_batch_size: SUB_BATCH_SIZE
      }
    end
  end
end
