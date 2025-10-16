# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class TempSetAllowImmediateNamespacesDeletionToFalse < Gitlab::Database::Migration[2.3]
  milestone '18.6'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  class MigrationApplicationSetting < MigrationRecord
    self.table_name = 'application_settings'

    jsonb_accessor :namespace_deletion_settings,
      allow_immediate_namespaces_deletion: [:boolean, { default: true }]
  end

  def up
    # On GitLab.com and Dedicated we don't allow bypassing deletion retention period
    MigrationApplicationSetting.last.update!(allow_immediate_namespaces_deletion: false)
  end

  def down
    # Revert back to the default value
    MigrationApplicationSetting.last.update!(allow_immediate_namespaces_deletion: true)
  end
end
