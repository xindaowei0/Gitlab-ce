# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddResourceGroupDefaultProcessModeToProjectSettings < Gitlab::Database::Migration[2.3]
  milestone '18.2'

  PROCESS_MODE_UNORDERED = 0

  def up
    add_column :project_ci_cd_settings, :resource_group_default_process_mode, :integer,
      default: PROCESS_MODE_UNORDERED, null: false, limit: 2
  end

  def down
    remove_column :project_ci_cd_settings, :resource_group_default_process_mode
  end
end
