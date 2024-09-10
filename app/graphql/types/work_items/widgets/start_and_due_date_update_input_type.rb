# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      class StartAndDueDateUpdateInputType < BaseInputObject
        graphql_name 'WorkItemWidgetStartAndDueDateUpdateInput'

        argument :due_date,
          Types::DateType,
          required: false,
          description: 'Due date for the work item.'

        argument :start_date,
          Types::DateType,
          required: false,
          description: 'Start date for the work item.'

        argument :is_fixed,
          ::GraphQL::Types::Boolean,
          required: false,
          description: 'Indicates if the work item is using fixed dates.'
      end
    end
  end
end
