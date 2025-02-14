# frozen_string_literal: true

module Users
  class MergeRequestDashboardPreferences < ApplicationRecord
    self.table_name = 'merge_request_dashboard_preferences'

    belongs_to :user
  end
end
