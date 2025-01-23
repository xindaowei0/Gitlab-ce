# frozen_string_literal: true

module API
  class ClusterDiscovery < ::API::Base
    before do
      authenticate!
    end

    feature_category :deployment_management
    urgency :low

    desc 'Discover all descendant certificate-based clusters in a group' do
      detail 'This feature was introduced in GitLab 17.9. It will be removed in 18.0.'
      success Entities::DiscoveredClusters
      failure [
        { code: 403, message: 'Forbidden' }
      ]
      tags %w[clusters]
    end
    params do
      requires :group_id, type: Integer, desc: 'The group ID to find all certificate-based clusters in the hierarchy'
    end
    get '/discover-cert-based-clusters' do
      group = find_group!(params[:group_id])

      # Get all descendant groups
      groups = GroupsFinder.new(
        current_user,
        {
          parent: group,
          include_parent_descendants: true,
          min_access_level: Gitlab::Access::MAINTAINER
        }
      ).execute
      groups = [group] + groups

      # Get all descendant projects
      projects = GroupProjectsFinder.new(
        group: group,
        current_user: current_user,
        params: { min_access_level: Gitlab::Access::MAINTAINER },
        options: { include_subgroups: true }
      ).execute

      group_clusters = groups
        .to_h { |group| [group.full_path, ClustersFinder.new(group, current_user, :all).execute] }
        .delete_if { |_, clusters| clusters.empty? }

      project_clusters = projects
        .to_h { |project| [project.path_with_namespace, ClustersFinder.new(project, current_user, :all).execute] }
        .delete_if { |_, clusters| clusters.empty? }

      present({ groups: group_clusters, projects: project_clusters }, with: Entities::DiscoveredClusters)
    end
  end
end
