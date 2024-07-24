# frozen_string_literal: true

module Types
  class GroupDependencyType < BaseObject
    graphql_name 'GroupDependencyType'
    description 'Represents a Group Dependency'

    field :id, ::Types::GlobalIDType, null: false, description: 'ID of the dependency.'
    field :name, GraphQL::Types::String, null: true, description: 'Name of the dependency.'
  end
end
