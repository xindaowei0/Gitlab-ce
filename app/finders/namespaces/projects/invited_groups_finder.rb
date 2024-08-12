# frozen_string_literal: true

# Projects::InvitedGroupsFinder
#
# Used to get the list of invited groups in the given project
# Arguments:
#   group
#   current_user
#   params:
#

module Namespaces
  module Projects
    class InvitedGroupsFinder
      include ::Projects::ProjectMembersHelper
      include Namespaces::GroupsFilter
      include Gitlab::Allowable

      attr_reader :project, :current_user, :params

      def initialize(project, current_user = nil, params = {})
        @project = project
        @current_user = current_user
        @params = params
      end

      def execute
        return Group.none unless can?(current_user, :read_project, project)

        group_links = project_group_links(project, include_relations)
        groups = Group.id_in(group_links.select(:group_id)).public_or_visible_to_user(current_user)
        sort(groups).with_route
      end

      private

      def include_relations
        [params[:relation].try(:to_sym)]
      end
    end
  end
end

Namespaces::Projects::InvitedGroupsFinder.prepend_mod
