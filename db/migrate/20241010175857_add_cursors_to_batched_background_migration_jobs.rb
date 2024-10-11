# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddCursorsToBatchedBackgroundMigrationJobs < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    add_column :batched_background_migration_jobs, :min_cursor, :jsonb, null: false, default: {}
    add_column :batched_background_migration_jobs, :max_cursor, :jsonb, null: false, default: {}
  end
end
