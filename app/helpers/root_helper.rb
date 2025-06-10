# frozen_string_literal: true

module RootHelper
  def homepage_app_data(current_user)
    {
      review_requested_link: merge_requests_dashboard_path(reviewer_username: current_user.username),
      assigned_to_you_link: merge_requests_dashboard_path(assignee_username: current_user.username)
    }
  end
end
