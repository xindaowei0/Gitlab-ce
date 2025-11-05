# frozen_string_literal: true

module Resolvers
  module WorkItems
    class TypesResolver < BaseResolver
      include LooksAhead

      type ::Types::WorkItems::TypeType.connection_type, null: true

      argument :name,
        ::Types::IssueTypeEnum,
        description: "Filter work item types by the given name.",
        required: false

      argument :filter_unavailable,
        ::GraphQL::Types::Boolean,
        description: "When true, returns only the available work item types for the current user.",
        required: false,
        experiment: { milestone: "18.6" }

      def resolve_with_lookahead(name: nil, filter_unavailable: false)
        context.scoped_set!(:resource_parent, object)

        ::WorkItems::TypesFinder
          .new(container: object)
          .execute(name: name, filter_unavailable: filter_unavailable)
          .then { |types| apply_lookahead(types) }
      end

      validates mutually_exclusive: %i[name filter_unavailable]

      private

      def preloads
        {
          widget_definitions: :enabled_widget_definitions
        }
      end
    end
  end
end
