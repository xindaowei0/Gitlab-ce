module Types
  module WorkItems
    module Views
      # rubocop: disable Graphql/AuthorizeTypes -- Authorization is done in the parent type
      class GroupedWorkItemListType < BaseObject
        graphql_name "WorkItemGroupedWorkItemList"

        field :list_definitions, [ListDefinitionType], null: true,
          description: "List of work item list definitions."
      end
      # rubocop: enable Graphql/AuthorizeTypes
    end
  end
end
