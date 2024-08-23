# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class BackfillPersonalAccessTokensSevenDaysNotificationSent < Gitlab::Database::Migration[2.2]
  # When using the methods "add_concurrent_index" or "remove_concurrent_index"
  # you must disable the use of transactions
  # as these methods can not run in an existing transaction.
  # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
  # that either of them is the _only_ method called in the migration,
  # any other changes should go in a separate migration.
  # This ensures that upon failure _only_ the index creation or removing fails
  # and can be retried or reverted easily.
  #
  # To disable transactions uncomment the following line and remove these
  # comments:
  disable_ddl_transaction!
  #
  # Configure the `gitlab_schema` to perform data manipulation (DML).
  # Visit: https://docs.gitlab.com/ee/development/database/migrations_for_multiple_databases.html
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []
  milestone '17.4'

  include ::Gitlab::Database::DynamicModelHelpers

  def up
    scope = ->(table) { table.where(expire_notification_delivered: true).where.not(expires_at: nil) }
    each_batch_range('personal_access_tokens', scope: scope, of: BATCH_SIZE) do |min, max|
      execute <<~SQL
        UPDATE personal_access_tokens
        SET seven_days_notification_sent_at = (expires_at - interval '7 days')
        WHERE expire_notification_delivered = true
          AND seven_days_notification_sent_at IS NULL
          AND expires_at IS NOT NULL
          AND id BETWEEN #{min} AND #{max}
      SQL
    end
  end
end
