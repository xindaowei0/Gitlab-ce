# frozen_string_literal: true

module Types
  module PermissionTypes
    class Group < BasePermissionType
      graphql_name 'GroupPermissions'

      abilities :read_group, :create_projects, :create_custom_emoji, :remove_group, :view_edit_page
      permission_field :can_leave,
        description: 'Indicates if the user has the permission to leave the group.'

      def can_leave
        current_user.can?(:destroy_group_member, object.member(current_user))
      end
    end
  end
end

::Types::PermissionTypes::Group.prepend_mod
