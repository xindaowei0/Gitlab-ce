# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      module Hierarchy
        # rubocop:disable Graphql/AuthorizeTypes -- we already authorize the work item itself
        class AllowedTypesType < BaseObject
          graphql_name 'WorkItemWidgetHierachyAllowedTypes'
          description 'Represents allowed types for the hierarchy widget'

          field :limit_reached, GraphQL::Types::Boolean,
            null: true,
            description: 'Has the maximim limit for child types been reached.'
          field :type, Types::WorkItems::TypeType,
            null: true,
            description: 'Allowed type for the hierarchy.'
        end
        # rubocop:enable Graphql/AuthorizeTypes
      end
    end
  end
end
