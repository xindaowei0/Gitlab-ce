# frozen_string_literal: true

class AddWebhookDetailsToJiraTrackerData < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def up
    add_column :jira_tracker_data, :vulnerabilities_webhook_id, :integer, default: nil
    add_column :jira_tracker_data, :encrypted_vulnerabilities_webhook_secret, :binary, default: nil
    add_column :jira_tracker_data, :encrypted_vulnerabilities_webhook_secret_iv, :binary, default: nil
  end

  def down
    remove_columns :jira_tracker_data, :vulnerabilities_webhook_id, :encrypted_vulnerabilities_webhook_secret,
      :encrypted_vulnerabilities_webhook_secret_iv
  end
end
