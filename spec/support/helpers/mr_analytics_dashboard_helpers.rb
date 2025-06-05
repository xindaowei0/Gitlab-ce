# frozen_string_literal: true

module MrAnalyticsDashboardHelpers
  def visit_mr_analytics_dashboard(project)
    visit project_analytics_dashboards_path(project)

    within_testid('dashboards-list') do
      click_link('Merge request analytics')
    end

    wait_for_all_requests
  end
end
