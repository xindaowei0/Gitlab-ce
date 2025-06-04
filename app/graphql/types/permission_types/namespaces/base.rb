# frozen_string_literal: true

module Types
  module PermissionTypes
    module Namespaces
      class Base < BasePermissionType
        graphql_name 'NamespacePermissions'

        abilities :admin_label

        ability_field :read_namespace

        permission_field :set_work_item_metadata,
          description: 'If `true`, the user can set work item metadata for new work items.'

        def set_work_item_metadata
          return false unless current_user

          # For new work items, check if user has guest access to the namespace
          # This replicates the logic from IssuePolicy rule for non-persisted work items:
          # rule { ~persisted & is_project_member & can?(:guest_access) }.enable :set_issue_metadata
          Ability.allowed?(current_user, :guest_access, object)
        end
      end
    end
  end
end

::Types::PermissionTypes::Namespaces::Base.prepend_mod
