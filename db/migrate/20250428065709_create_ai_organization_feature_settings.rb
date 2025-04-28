# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateAiOrganizationFeatureSettings < Gitlab::Database::Migration[2.3]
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
  milestone '18.0'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []

  def change
    # Factory: ee/spec/factories/ai/organization_feature_settings.rb
    create_table :ai_organization_feature_settings do |t|
      t.timestamps_with_timezone null: false
      t.references :organization, foreign_key: { on_delete: :cascade }, null: false
      t.integer :feature, null: false, limit: 2
      t.text :offered_model_ref, limit: 255, null: true
      t.text :offered_model_name, limit: 255, null: true
    end
  end
end
