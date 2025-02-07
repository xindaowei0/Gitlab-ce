module Types
  module WorkItems
    module Views
      # rubocop: disable Graphql/AuthorizeTypes -- Authorization is done in the parent type
      class ListDefinitionGroupByLabelType < BaseObject
        graphql_name "WorkItemListDefinitionGroupByLabel"

        implements ListDefinitionGroupByInterface

        field :label, ::Types::LabelType, null: true,
          description: "Input parameters for a mutation."
      end
      # rubocop: enable Graphql/AuthorizeTypes
    end
  end
end
