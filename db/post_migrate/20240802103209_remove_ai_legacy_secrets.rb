# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveAiLegacySecrets < Gitlab::Database::Migration[2.2]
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
  milestone '17.3'

  def up
    with_lock_retries do
      remove_column :application_settings, :encrypted_openai_api_key, :binary
      remove_column :application_settings, :encrypted_openai_api_key_iv, :binary
      remove_column :application_settings, :encrypted_anthropic_api_key, :binary
      remove_column :application_settings, :encrypted_anthropic_api_key_iv, :binary
      remove_column :application_settings, :encrypted_vertex_ai_credentials, :binary
      remove_column :application_settings, :encrypted_vertex_ai_credentials_iv, :binary
      remove_column :application_settings, :encrypted_vertex_ai_access_token, :binary
      remove_column :application_settings, :encrypted_vertex_ai_access_token_iv, :binary
    end
  end

  def down
    with_lock_retries do
      add_column :application_settings, :encrypted_openai_api_key, :binary
      add_column :application_settings, :encrypted_openai_api_key_iv, :binary
      add_column :application_settings, :encrypted_anthropic_api_key, :binary
      add_column :application_settings, :encrypted_anthropic_api_key_iv, :binary
      add_column :application_settings, :encrypted_vertex_ai_credentials, :binary
      add_column :application_settings, :encrypted_vertex_ai_credentials_iv, :binary
      add_column :application_settings, :encrypted_vertex_ai_access_token, :binary
      add_column :application_settings, :encrypted_vertex_ai_access_token_iv, :binary
    end
  end
end
