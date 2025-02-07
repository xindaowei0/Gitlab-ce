module Types
  module WorkItems
    module Views
      # rubocop: disable Graphql/AuthorizeTypes -- Authorization is done in the parent type
      class ListDefinitionGroupByStateType < BaseObject
        graphql_name "WorkItemListDefinitionGroupByState"

        implements ListDefinitionGroupByInterface

        field :state, ::Types::IssuableStateEnum, null: true,
          description: "State grouped by."
      end
      # rubocop: enable Graphql/AuthorizeTypes
    end
  end
end
