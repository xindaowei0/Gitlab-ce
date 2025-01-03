# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      # Disabling widget level authorization as it might be too granular
      # and we already authorize the parent work item
      # rubocop:disable Graphql/AuthorizeTypes -- reason above
      class CustomStatusType < BaseObject
        graphql_name 'WorkItemWidgetCustomStatus'
        description 'Represents Custom Status widget'

        implements Types::WorkItems::WidgetInterface

        field :id, GraphQL::Types::String,
          null: true,
          description: 'ID of the Custom Status.'

        field :name, GraphQL::Types::String,
          null: true,
          description: 'Name of the Custom Status.'

        field :icon_name, GraphQL::Types::String,
          null: true,
          description: 'Icon name of the Custom Status.'
      end
      # rubocop:enable Graphql/AuthorizeTypes
    end
  end
end
