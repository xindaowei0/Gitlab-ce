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

      argument :only_available,
        ::GraphQL::Types::Boolean,
        description: "When true, returns only the available work item types for the current user.",
        required: false,
        experiment: { milestone: "18.6" }

        def resolve_with_lookahead(name: nil, only_available: false)
        context.scoped_set!(:resource_parent, object)

        # For simplicity:
        ::WorkItems::TypeProvider.new(object.root_ancestor).all
        # TODO: Use the types finder, but rework it so it uses the TypeProvider and uses objects instead of strings?
        # ::WorkItems::TypesFinder
        #   .new(container: object)
        #   .execute(name: name, only_available: only_available)
        #   .then { |types| apply_lookahead(types) }
      end

      # private

      # def preloads
      #   {
      #     widget_definitions: :enabled_widget_definitions
      #   }
      # end
    end
  end
end
