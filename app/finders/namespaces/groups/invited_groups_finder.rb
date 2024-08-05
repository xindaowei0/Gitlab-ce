# frozen_string_literal: true

# InvitedGroupsFinder
#
# Used to get the list of invited groups in the given group
# Arguments:
#   group
#   current_user
#   params:
#     relations: string
#     search: string
#
module Namespaces
  module Groups
    class InvitedGroupsFinder
      include Namespaces::GroupsFilter
      include Gitlab::Allowable

      attr_reader :group, :current_user, :params

      def initialize(group, current_user = nil, params = {})
        @group = group
        @current_user = current_user
        @params = params
      end

      def execute
        return Group.none unless can?(current_user, :read_group, group)

        groups = Group.group_group_links(group, include_relations).public_or_visible_to_user(current_user)
        groups = filter_invited_groups(groups)
        sort(groups).with_route
      end

      private

      def filter_invited_groups(groups)
        by_search(groups)
      end

      def include_relations
        case params[:relation]
        when 'direct'
          [:direct]
        when 'inherited'
          [:inherited]
        else
          []
        end
      end
    end
  end
end

Namespaces::Groups::InvitedGroupsFinder.prepend_mod
