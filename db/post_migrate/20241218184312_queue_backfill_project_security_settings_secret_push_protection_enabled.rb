# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on when/how to queue batched background migrations

# Update below commented lines with appropriate values.

class QueueBackfillProjectSecuritySettingsSecretPushProtectionEnabled < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  # Select the applicable gitlab schema for your batched background migration
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = "BackfillProjectSecuritySettingsSecretPushProtectionEnabled"
   DELAY_INTERVAL = 2.minutes
   BATCH_SIZE = 1000
   SUB_BATCH_SIZE = 100

  def up
    # If you are requeueing an already executed migration, you need to delete the prior batched migration record
    # for the new enqueue to be executed, else, you can delete this line.
    # delete_batched_background_migration(MIGRATION, :project_security_settings, :secret_push_protection_enabled, [])

    queue_batched_background_migration(
      MIGRATION,
      :project_security_settings,
      :secret_push_protection_enabled,
      job_interval: DELAY_INTERVAL,
      batch_size: BATCH_SIZE,
      sub_batch_size: SUB_BATCH_SIZE
    )
  end

  def down
    delete_batched_background_migration(MIGRATION, :project_security_settings, :secret_push_protection_enabled, [])
  end
end
