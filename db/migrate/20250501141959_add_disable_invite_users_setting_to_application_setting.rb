# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddDisableInviteUsersSettingToApplicationSetting < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  def change
    add_column :application_settings, :disable_invite_users, :boolean, default: false, null: false
  end
end
