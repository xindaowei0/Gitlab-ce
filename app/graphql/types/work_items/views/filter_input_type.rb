module Types
  module WorkItems
    module Views
      class FilterInputType < Types::BaseInputObject
        graphql_name 'WorkItemListViewFilterInput'
        description 'Input type for work item list view filter'

        include ::WorkItems::SharedFilterArguments
      end
    end
  end
end
