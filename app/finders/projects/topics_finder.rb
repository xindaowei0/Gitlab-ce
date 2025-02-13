# frozen_string_literal: true

# Used to filter project topics by a set of params
#
# Arguments:
#   params:
#     search: string
#     visible_projects_only: boolean - When true, the `total_projects_count` of the topics will only
#                       include projects visible to the `current_user`.
module Projects
  class TopicsFinder
    def initialize(current_user, organization_id:, params: {})
      @params = params
      @current_user = current_user
      @organization_id = organization_id
    end

    def execute
      topics = Projects::Topic.for_organization(organization_id).order_by_non_private_projects_count
      topics = by_visible_projects(topics)
      topics = by_without_projects(topics)
      by_search(topics)
    end

    private

    attr_reader :current_user, :params, :organization_id

    def by_search(topics)
      return topics unless params[:search].present?

      topics.search(params[:search]).reorder_by_similarity(params[:search])
    end

    def by_without_projects(topics)
      return topics unless params[:without_projects]

      topics.without_assigned_projects
    end

    def by_visible_projects(topics)
      return topics unless params[:visible_projects_only]

      topics.with_visibility_aware_projects_count(current_user)
    end
  end
end
