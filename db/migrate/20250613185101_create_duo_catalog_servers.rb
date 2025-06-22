# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateDuoCatalogServers < Gitlab::Database::Migration[2.3]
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
    create_table :duo_catalog_servers do |t|
      t.text :server_id, null: false, limit: 255
      t.text :server_name, null: false, limit: 255
      t.text :description, limit: 255
      t.text :repository, null: false, limit: 255
      t.text :server_type, null: false, limit: 50
      t.references :organization, foreign_key: { to_table: :organizations, on_delete: :cascade }, null: false,
        index: true

      t.timestamps_with_timezone null: false
    end

    add_index :duo_catalog_servers, [:server_name, :organization_id], unique: true
    add_index :duo_catalog_servers, :server_id, unique: true
  end
end
