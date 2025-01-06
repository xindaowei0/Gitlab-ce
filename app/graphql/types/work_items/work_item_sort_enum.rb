# frozen_string_literal: true

module Types
  module WorkItems
    class WorkItemSortEnum < SortEnum
      graphql_name 'WorkItemSort'
      description 'Values for sorting work items'

      def self.generate_values(values)
        Kassio.log(values)
      end
    end
  end
end
