# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class BackgroundMigrationCustomBatching < Gitlab::Database::Migration[2.2]
  milestone '16.11'

  def change
    add_column :batched_background_migration_jobs, :min_cursor, :jsonb, null: false, default: {}
    add_column :batched_background_migration_jobs, :max_cursor, :jsonb, null: false, default: {}
    # TODO: split the migration-wide min/max cursor below here to a different migration
    add_column :batched_background_migrations, :min_cursor, :jsonb, null: false, default: {}
    add_column :batched_background_migrations, :max_cursor, :jsonb, null: false, default: {}
  end
end
