# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreatePersonalAccessTokenAdvancedScopes < Gitlab::Database::Migration[2.2]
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
  milestone '17.2'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []

  def up
    create_table :personal_access_token_advanced_scopes do |t|
      t.references :personal_access_token, foreign_key: { on_delete: :cascade }, null: false
      t.text :methods, array: true, default: [], null: false, limit: 255
      t.text :path_regex, null: false, limit: 4096

      t.timestamps_with_timezone null: false
    end
    add_concurrent_index :personal_access_token_advanced_scopes, :personal_access_token_id,
      name: 'index_pat_advanced_scopes_on_personal_access_token_id'
  end

  def down
    remove_concurrent_index :personal_access_token_advanced_scopes, :personal_access_token_id,
      name: 'index_pat_advanced_scopes_on_personal_access_token_id'
    drop_table :personal_access_token_advanced_scopes
  end
end
