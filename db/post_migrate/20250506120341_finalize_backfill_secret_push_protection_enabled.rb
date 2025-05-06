# frozen_string_literal: true

class FinalizeBackfillSecretPushProtectionEnabled < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  MIGRATION = 'BackfillSecretPushProtectionEnabled'
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1_000
  SUB_BATCH_SIZE = 100
  MAX_BATCH_SIZE = 10_000

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    ensure_batched_background_migration_is_finished(
      job_class_name: MIGRATION,
      table_name: :project_security_settings,
      column_name: :project_id,
      job_arguments: [
        job_interval: DELAY_INTERVAL,
        batch_size: BATCH_SIZE,
        sub_batch_size: SUB_BATCH_SIZE,
        max_batch_size: MAX_BATCH_SIZE
      ],
      finalize: true
    )
  end

  def down
    # no-op
  end
end
