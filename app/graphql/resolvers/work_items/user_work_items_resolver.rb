# frozen_string_literal: true

module Resolvers
  module WorkItems
    class UserWorkItemsResolver < ::Resolvers::WorkItemsResolver
      extend ::Gitlab::Utils::Override

      type Types::WorkItemType.connection_type, null: true

      override :resolve_with_lookahead
      def resolve_with_lookahead(**args)
        Gitlab::Graphql::Loaders::IssuableLoader.new(
          resource_parent,
          finder(prepare_finder_params(args))
        ).batching_find_all { |q| apply_lookahead(q) }
      end
    end
  end
end
