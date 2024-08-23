# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AllowTopLevelGroupOwnersToCreateServiceAccounts < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  enable_lock_retries!

  def change
    add_column :application_settings,
      :allow_top_level_group_owners_to_create_service_accounts,
      :boolea,
      default: false,
      null: false
  end
end
