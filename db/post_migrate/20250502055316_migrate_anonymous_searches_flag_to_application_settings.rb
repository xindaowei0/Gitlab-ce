# frozen_string_literal: true

class MigrateAnonymousSearchesFlagToApplicationSettings < Gitlab::Database::Migration[2.3]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '18.0'

  class ApplicationSetting < MigrationRecord
    self.table_name = 'application_settings'
  end

  def up; end

  def down; end
end
