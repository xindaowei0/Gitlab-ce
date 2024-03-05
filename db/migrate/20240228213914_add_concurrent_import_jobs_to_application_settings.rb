# frozen_string_literal: true

class AddConcurrentImportJobsToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '16.10'
  enable_lock_retries!

  def change
    add_column :application_settings, :concurrent_github_import_jobs_limit, :integer, default: 1000, null: false
    add_column :application_settings, :concurrent_bitbucket_import_jobs_limit, :integer, default: 100, null: false
    add_column :application_settings, :concurrent_bitbucket_server_import_jobs_limit, :integer, default: 100,
      null: false
  end
end
