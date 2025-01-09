# frozen_string_literal: true

module Types
  module WorkItems
    class ResourceType < BaseObject
      graphql_name 'WorkItemResource'

      authorize :read_work_item

      field :url,
        GraphQL::Types::String,
        null: false,
        description: 'URL of resource.'
    end
  end
end
