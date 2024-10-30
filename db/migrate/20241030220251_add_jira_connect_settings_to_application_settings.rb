# frozen_string_literal: true

class AddJiraConnectSettingsToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    add_column :application_settings, :jira_connect_settings, :jsonb, default: {}, null: false
  end
end
