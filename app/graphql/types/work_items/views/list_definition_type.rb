module Types
  module WorkItems
    module Views
      # rubocop: disable Graphql/AuthorizeTypes -- Authorization is done in the parent type
      class ListDefinitionType < BaseObject
        graphql_name "WorkItemListDefinition"

        field :add_mutation_params, [::Types::WorkItems::Views::MutationParamType], null: true,
          description: "Input parameters for a mutation."
        field :relative_position, Integer, null: true, description: "Position of the list within all lists."
        field :remove_mutation_params, [::Types::WorkItems::Views::MutationParamType], null: true,
          description: "Input parameters for a mutation."
        field :grouped_by, ::Types::WorkItems::Views::ListDefinitionGroupByInterface, null: true,
        description: "Group by definition."

      end
      # rubocop: enable Graphql/AuthorizeTypes
    end
  end
end
