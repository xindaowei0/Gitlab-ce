# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      # Disabling widget level authorization as it might be too granular
      # and we already authorize the parent work item
      # rubocop:disable Graphql/AuthorizeTypes -- reason above
      class StatusType < BaseObject
        graphql_name 'WorkItemWidgetStatus'
        description 'Represents Status widget'

        implements ::Types::WorkItems::WidgetInterface

        # TODO change the ID to Status model ID while implementing
        # https://gitlab.com/gitlab-org/gitlab/-/issues/498393
        field :id, ::Types::GlobalIDType[::WorkItems::Widgets::Status],
          null: false,
          experiment: { milestone: '17.8' },
          description: 'ID of the status.'

        field :name, GraphQL::Types::String,
          null: true,
          experiment: { milestone: '17.8' },
          description: 'Name of the status.'

        field :icon_name, GraphQL::Types::String,
          null: true,
          experiment: { milestone: '17.8' },
          description: 'Icon name of the status.'
      end
      # rubocop:enable Graphql/AuthorizeTypes
    end
  end
end
