# frozen_string_literal: true

class AddWorkspacesOauthApplicationIdToApplicationSettings < Gitlab::Database::Migration[2.3]
  milestone '18.2'

  # @return [void]
  def change
    add_column :application_settings, :workspaces_oauth_application_id, :integer
  end
end
