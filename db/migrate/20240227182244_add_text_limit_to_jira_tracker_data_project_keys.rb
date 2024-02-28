# frozen_string_literal: true

class AddTextLimitToJiraTrackerDataProjectKeys < Gitlab::Database::Migration[2.2]
  milestone '16.10'

  disable_ddl_transaction!

  def up
    add_text_limit :jira_tracker_data, :project_keys, 4096
  end

  def down
    remove_text_limit :jira_tracker_data, :project_keys
  end
end
