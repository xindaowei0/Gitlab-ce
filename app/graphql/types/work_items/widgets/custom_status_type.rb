# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      # Disabling widget level authorization as it might be too granular
      # and we already authorize the parent work item
      # rubocop:disable Graphql/AuthorizeTypes -- reason above
      class CustomStatusType < BaseObject
        graphql_name 'WorkItemWidgetCustomStatus'
        description 'Represents Status widget'

        implements Types::WorkItems::WidgetInterface

        # We could use a `status` field instead.
        # That way we could easily expose changed_to_status_at which is not part of the status
        field :id, Types::GlobalIDType,
          null: true,
          description: 'ID of the status.'

        field :name, GraphQL::Types::String,
          null: true,
          description: 'Name of the status.'

        field :icon_name, GraphQL::Types::String,
          null: true,
          description: 'Icon name of the status.'

        field :color, GraphQL::Types::String,
          null: true,
          description: 'Color of the status.'

        field :position, GraphQL::Types::Int,
          null: true,
          description: 'Position of the status within its category.'
      end
      # rubocop:enable Graphql/AuthorizeTypes
    end
  end
end
