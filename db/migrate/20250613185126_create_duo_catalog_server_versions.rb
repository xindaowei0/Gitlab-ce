# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateDuoCatalogServerVersions < Gitlab::Database::Migration[2.3]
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
  milestone '18.1'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []

  def change
    create_table :duo_catalog_server_versions do |t|
      t.text :version_string, null: false, limit: 255
      t.datetime_with_timezone :release_date
      t.boolean :is_latest, default: false
      t.text :definition, limit: 255
      t.references :duo_catalog_server, foreign_key: { on_delete: :cascade }, null: false, index: true

      t.timestamps_with_timezone null: false
    end

    add_index :duo_catalog_server_versions, [:version_string, :duo_catalog_server_id], unique: true,
      name: 'idx_catalog_versions_on_version_and_server_id'
  end
end
