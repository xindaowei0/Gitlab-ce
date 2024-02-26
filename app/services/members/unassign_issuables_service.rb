# frozen_string_literal: true

module Members
  class UnassignIssuablesService
    attr_reader :user, :entity, :requesting_user

    # @param [User] user user whose membership is being deleted from entity
    # @param [Group, Project] entity
    # @param [User] requesting_user user who initiated the membership deletion of `user`
    def initialize(user, entity, requesting_user)
      @user = user
      @requesting_user = requesting_user
      @entity = entity
    end

    def execute
      return unless entity && user

      project_ids = entity.is_a?(Group) ? entity.all_projects.select(:id) : [entity.id]

      if Feature.enabled?(:new_unassignment_service)
        return unless requesting_user

        unassign_from_issues(project_ids)
        unassign_from_merge_requests(project_ids)
      else
        user.issue_assignees.on_issues(Issue.in_projects(project_ids).select(:id)).delete_all
        user.merge_request_assignees.in_projects(project_ids).delete_all
      end

      user.invalidate_cache_counts
    end

    private

    def unassign_from_issues(project_ids)
      assigned_issues = []

      IssueAssignee
        .for_assignee(user)
        .on_issues(Issue.in_projects(project_ids))
        .each_batch(column: :issue_id) do |assignees|
          assigned_issues << assignees.map(&:issue_id)
        end

      assigned_issues.flatten.each do |issue_id|
        issue = Issue.find(issue_id)

        Issues::UpdateService.new(
          container: issue.project,
          current_user: requesting_user,
          params: { assignee_ids: new_assignee_ids(issue) }
        ).execute(issue)
      end
    end

    def unassign_from_merge_requests(project_ids)
      assigned_merge_requests = []

      MergeRequestAssignee
        .for_assignee(user)
        .in_projects(project_ids)
        .each_batch(column: :merge_request_id) do |assignees|
          assigned_merge_requests << assignees.map(&:merge_request_id)
        end

      assigned_merge_requests.flatten.each do |merge_request_id|
        merge_request = MergeRequest.find(merge_request_id)

        ::MergeRequests::UpdateAssigneesService.new(
          project: merge_request.project,
          current_user: requesting_user,
          params: { assignee_ids: new_assignee_ids(merge_request) }
        ).execute(merge_request)
      end
    end

    def new_assignee_ids(issuable)
      issuable.assignees.map(&:id) - [user.id]
    end
  end
end
