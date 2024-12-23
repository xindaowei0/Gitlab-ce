# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddDisableRopcWithoutCredsToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    add_column(:application_settings, :ropc_without_client_credentials, :boolean, default: true, null: false)
  end
end
