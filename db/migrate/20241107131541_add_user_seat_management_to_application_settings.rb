# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddUserSeatManagementToApplicationSettings < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '17.6'

  def change
    add_column :application_settings, :user_seat_management, :jsonb, default: {}, null: false
  end
end
