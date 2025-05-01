# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class BackfillProtectionPathOnApplicationSettings < Gitlab::Database::Migration[2.3]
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
  # disable_ddl_transaction!
  #
  # Configure the `gitlab_schema` to perform data manipulation (DML).
  # Visit: https://docs.gitlab.com/ee/development/database/migrations_for_multiple_databases.html
  # restrict_gitlab_migration gitlab_schema: :gitlab_main

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []
  milestone '18.0'
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    # Convert the Ruby array to properly quoted SQL array elements
    paths = ApplicationSetting::DEFAULT_PROTECTED_PATHS
    sql_paths = paths.map { |path| ApplicationRecord.connection.quote(path) }.join(', ')

    execute <<~SQL
      UPDATE application_settings
      SET protected_paths = ARRAY[#{sql_paths}]::text[]
      WHERE protected_paths IS NULL
    SQL
  end

  def down
    execute <<~SQL
      UPDATE application_settings
      SET protected_paths = NULL
    SQL
  end
end
