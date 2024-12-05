# frozen_string_literal: true

module Types
  module WorkItems
    class ResourceType < BaseObject
      graphql_name 'ResourceWorkItemType'

      authorize :read_work_item

      field :title,
        GraphQL::Types::String,
        null: true,
        description: 'Title of resource.'

      field :url,
        GraphQL::Types::String,
        null: false,
        description: 'URL of resource.'
    end
  end
end

Types::WorkItems::ResourceType.prepend_mod
