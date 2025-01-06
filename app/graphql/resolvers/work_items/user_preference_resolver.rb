# frozen_string_literal: true

module Resolvers
  module WorkItems
    class UserPreferenceResolver < BaseResolver
      type Types::WorkItems::UserPreferenceType.connection_type, null: true

      # argument :namespace,
      #   Types::NamespaceType,
      #   description: 'Filter user preferences by the given namespace.'

      argument :work_item_type,
        Types::GlobalIDType[::WorkItems::Type],
        description: 'Filter user preferences by the given namespace.'

      def resolve(work_item_type:)
        ::WorkItems::UserPreference.where(
          user: current_user,
          namespace: object,
          work_item_type_id: work_item_type.model_id
        )
      end
    end
  end
end
