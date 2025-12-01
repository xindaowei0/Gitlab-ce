# frozen_string_literal: true

module Types
  module WorkItems
    # rubocop: disable Graphql/AuthorizeTypes -- Authorization is done in the parent type
    class ConfigurationType < BaseObject
      graphql_name 'WorkItemConfiguration'

      field :use_legacy_view, GraphQL::Types::Boolean,
        description: 'Whether to use the legacy view for this work item type.', null: true

      def use_legacy_view
        # This is a test field that can be extended with actual logic
        # For now, it returns a default value based on the parent object
        object.respond_to?(:use_legacy_view) ? object.use_legacy_view : false
      end
    end
    # rubocop: enable Graphql/AuthorizeTypes
  end
end
