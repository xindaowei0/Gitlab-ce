# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateProjectDuoCatalogResources < Gitlab::Database::Migration[2.3]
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
    create_table :project_duo_catalog_resources do |t|
      t.references :project, foreign_key: { on_delete: :cascade }, null: false, index: true
      t.references :duo_catalog_server_version, foreign_key: { on_delete: :cascade }, null: false, index: { name: 'idx_proj_duo_cat_resources_on_duo_cat_server_version_id' }
      t.text :configuration, limit: 10000
      t.boolean :is_active, default: true
      t.datetime_with_timezone :last_used_at

      t.timestamps_with_timezone null: false
    end

    add_index :project_duo_catalog_resources, [:project_id, :duo_catalog_server_version_id], unique: true,
      name: 'idx_project_duo_cat_resources_project_and_version'
  end
end
