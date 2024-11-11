# frozen_string_literal: true

module Types
  module WorkItems
    class DescriptionTemplatesType < BaseObject
      graphql_name 'WorkItemDescriptionTemplatesType'

      authorize :read_work_item

      field :content, GraphQL::Types::String,
        description: 'Content of Description Template.', null: false
      field :id, GraphQL::Types::ID,
        description: 'Id of Description Template.', null: false
      field :name, GraphQL::Types::String,
        description: 'Name of Description Template.', null: false
    end
  end
end
