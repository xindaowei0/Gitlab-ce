# frozen_string_literal: true

module Types
  module WorkItems
    class UserPreferenceType < BaseObject
      graphql_name 'WorkItemUserPreference'

      field :sort,
        Types::WorkItemSortEnum,
        description: 'Sort order for work item lists.'

      def sort
        object.sort&.to_sym
      end
    end
  end
end
