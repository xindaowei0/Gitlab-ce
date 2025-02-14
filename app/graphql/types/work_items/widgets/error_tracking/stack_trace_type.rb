# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      module ErrorTracking
        # Disabling widget level authorization as it might be too granular
        # and we already authorize the parent work item
        # rubocop:disable Graphql/AuthorizeTypes -- reason above
        class StackTraceType < BaseObject
          graphql_name 'ErrorTrackingStackTrace'
          description 'Represents a stack trace'

          implements Types::WorkItems::Widgets::ErrorTracking::StackTraceInterface

          connection_type_class Types::CountableConnectionType
        end
        # rubocop:enable Graphql/AuthorizeTypes
      end
    end
  end
end
