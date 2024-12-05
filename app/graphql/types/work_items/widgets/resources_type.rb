# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      # Disabling widget level authorization as it might be too granular
      # and we already authorize the parent work item
      # rubocop:disable Graphql/AuthorizeTypes -- reason above
      class ResourcesType < BaseObject
        graphql_name 'WorkItemWidgetResources'
        description 'Represents the resources widget'

        implements Types::WorkItems::WidgetInterface

        field :resources,
          Types::WorkItems::ResourceType.connection_type,
          null: true,
          description: 'Resources for the work item.',
          method: :zoom_meetings
      end
      # rubocop:enable Graphql/AuthorizeTypes
    end
  end
end
