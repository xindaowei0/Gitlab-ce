# frozen_string_literal: true

class AddMergeRequestDashboardIncludeAuthoredToUserPreferences < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    add_column :user_preferences, :merge_request_dashboard_include_authored, :boolean, default: false, null: false
  end
end
