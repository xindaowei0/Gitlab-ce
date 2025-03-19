# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddOrganizationIdToBulkImports < Gitlab::Database::Migration[2.2]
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
  # restrict_gitlab_migration gitlab_schema: :gitlab_main

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []
  milestone '17.11'

  DEFAULT_ORGANIZATION_ID = 1

  def up
    with_lock_retries do
      add_column :bulk_imports, :organization_id, :bigint, if_not_exists: true, default: DEFAULT_ORGANIZATION_ID
    end

    add_concurrent_index :bulk_imports, :organization_id

    add_concurrent_foreign_key :bulk_imports, :organizations, column: :organization_id, on_delete: :cascade
  end

  def down
    with_lock_retries { remove_column :bulk_imports, :organization_id, if_exists: true }
  end
end
