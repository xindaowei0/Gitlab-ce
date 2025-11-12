# frozen_string_literal: true

module Types
  module Namespaces
    module Metadata
      class GroupNamespaceMetadataType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- parent is already authorized
        graphql_name 'GroupNamespaceMetadataType'
        implements ::Types::Namespaces::Metadata

        alias_method :group, :object

        def issue_repositioning_disabled?
          group.root_ancestor.issue_repositioning_disabled?
        end

        def can_show_new_work_item?
          return false if group.self_or_ancestors_archived?
          return false unless current_user

          can?(current_user, :create_work_item, group)
        end

        def has_projects?
          GroupProjectsFinder.new(group: group, current_user: current_user).execute.exists?
        end

        def namespace_id
          group.id.to_s
        end
      end
    end
  end
end
