# frozen_string_literal: true

class AddJiraVerificationFieldsToJiraTrackerData < ActiveRecord::Migration[7.0]
  def change
    add_column :jira_tracker_data, :jira_check_enabled, :boolean, default: false, null: false
    add_column :jira_tracker_data, :jira_assignee_check_enabled, :boolean, default: false, null: false
    add_column :jira_tracker_data, :jira_status_check_enabled, :boolean, default: false, null: false
    add_column :jira_tracker_data, :jira_allowed_statuses_string, :text
    add_column :jira_tracker_data, :jira_exists_check_enabled, :boolean, default: false, null: false
  end
end