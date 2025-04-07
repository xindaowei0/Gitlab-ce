# frozen_string_literal: true

class QueueEnableRestrictUserDefinedVariables < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  MIGRATION = "EnableRestrictUserDefinedVariables"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  def up
    return if skip_migration?

    queue_batched_background_migration(
      MIGRATION,
      :project_ci_cd_settings,
      :id,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    return if skip_migration?

    delete_batched_background_migration(MIGRATION, :project_ci_cd_settings, :id, [])
  end

  private

  def skip_migration?
    !(Gitlab.com? || Gitlab.dev_or_test_env?)
  end
end
