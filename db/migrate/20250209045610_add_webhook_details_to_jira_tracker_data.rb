# frozen_string_literal: true

class AddWebhookDetailsToJiraTrackerData < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  def up
    add_column :jira_tracker_data, :vulnerabilities_webhook_id, :integer, default: nil
    add_column :jira_tracker_data, :vulnerabilities_webhook_secret, :text, default: nil

    add_text_limit :jira_tracker_data, :vulnerabilities_webhook_secret, 32
  end

  def down
    remove_columns :jira_tracker_data, :vulnerabilities_webhook_id, :vulnerabilities_webhook_secret
  end
end
