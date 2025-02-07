# frozen_string_literal: true

module Types
  module WorkItems
    module Views
      module ListDefinitionGroupByInterface
        include ::Types::BaseInterface

        graphql_name 'WorkItemListDefinitionGroupBy'

        field :type, GraphQL::Types::String, null: false,
          description: 'Type of the group by.'

        def self.resolve_type(object, context)
          if object[:label].present?
            return ::Types::WorkItems::Views::ListDefinitionGroupByLabelType
          end

          if object[:state].present?
            return ::Types::WorkItems::Views::ListDefinitionGroupByStateType
          end
        end

        orphan_types(
          ::Types::WorkItems::Views::ListDefinitionGroupByLabelType,
          ::Types::WorkItems::Views::ListDefinitionGroupByStateType
        )
      end
    end
  end
end
