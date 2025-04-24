# frozen_string_literal: true

module Types
  module WorkItems
    class WorkItemParentReferenceType < BaseInputObject
      graphql_name 'WorkItemParentReference'

      argument :iids, [GraphQL::Types::String],
        required: true,
        description: 'List of IIDs of work items. For example, `["1", "2"]`.'

      argument :project_path, GraphQL::Types::String,
        required: false,
        description: 'Project path to filter work items under a specific project.'

      argument :group_path, GraphQL::Types::String,
        required: false,
        description: 'Group path to filter work items under a specific group.'

      validates mutually_exclusive: [:project_path, :group_path]
    end
  end
end
