# frozen_string_literal: true

module Issues
  module IssueTypeHelpers
    # @param object [Issue, Project]
    # @param issue_type [String, Symbol]
    def create_issue_type_allowed?(object, issue_type)
      # TODO: Pass project or project/namespace of issue properly
      # See https://gitlab.com/groups/gitlab-org/-/work_items/20287
      ::WorkItems::TypesFramework::Provider.new(object).find_by_base_type(issue_type).present? &&
        can?(current_user, :"create_#{issue_type}", object)
    end
  end
end
