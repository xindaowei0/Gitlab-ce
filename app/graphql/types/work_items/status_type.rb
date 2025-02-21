# frozen_string_literal: true

module Types
  module WorkItems
    class StatusType < BaseObject
      graphql_name 'WorkItemStatusType'

      authorize :read_work_item_type

      field :id, Types::GlobalIDType,
        null: true,
        experiment: { milestone: '17.10' },
        description: 'ID of the status.'

      field :name, GraphQL::Types::String,
        null: true,
        experiment: { milestone: '17.10' },
        description: 'Name of the status.'

      field :icon_name, GraphQL::Types::String,
        null: true,
        experiment: { milestone: '17.10' },
        description: 'Icon name of the status.'

      field :color, GraphQL::Types::String,
        null: true,
        experiment: { milestone: '17.10' },
        description: 'Color of the status.'

      field :position, GraphQL::Types::Int,
        null: true,
        experiment: { milestone: '17.10' },
        description: 'Position of the status within its category.'
    end
  end
end
