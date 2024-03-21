# frozen_string_literal: true

module Projects
  module IssuesHelper
    include ChecksCollaboration

    def create_mr_tracking_data(can_create_mr, can_create_confidential_mr)
      if can_create_confidential_mr
        { event_tracking: 'click_create_confidential_mr_issues_list' }
      elsif can_create_mr
        { event_tracking: 'click_create_mr_issues_list' }
      else
        {}
      end
    end

    def default_target(project)
      target = project.default_merge_request_target
      target = project unless target.present? && can?(current_user, :create_merge_request_in, target)

      target
    end

    def target_projects(project)
      return [] unless project.forked?

      target = default_target(project)

      MergeRequestTargetProjectFinder
        .new(current_user: current_user, source_project: project, project_feature: :repository)
        .execute(include_routes: false)
        .limit(20)
        .filter { |target_project| can?(current_user, :create_merge_request_in, target_project) }
        .sort { |target_project, _| target_project.id == target.id ? 0 : 1 }
    end
  end
end
