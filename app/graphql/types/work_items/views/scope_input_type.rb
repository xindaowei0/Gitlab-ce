module Types
  module WorkItems
    module Views
      class ScopeInputType < Types::BaseInputObject
        graphql_name 'WorkItemListViewScopeInput'
        description 'Input type for work item list view scope'

        argument :board_id, GraphQL::Types::ID,
                required: true,
                description: 'ID of the board to scope the work items to'
      end
    end
  end
end
