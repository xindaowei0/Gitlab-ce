# frozen_string_literal: true

class AddProjectKeysToJiraTrackerData < Gitlab::Database::Migration[2.2]
  # rubocop:disable Migration/AddLimitToTextColumns -- added in a separate migration
  # limit is added in 20240227182244_add_text_limit_to_jira_tracker_data_project_keys.rb
  milestone '16.10'

  def change
    add_column :jira_tracker_data, :project_keys, :text
  end
  # rubocop:enable Migration/AddLimitToTextColumns
end
