# frozen_string_literal: true

module Types
  # rubocop: disable Graphql/AuthorizeTypes -- this type is authorized by the resolver
  module Ci
    class JobTokenAuthLogProjectType < BaseObject
      graphql_name 'CiJobTokenAuthLogProject'

      field :id, GraphQL::Types::ID,
        null: false,
        description: 'ID of the project.'

      field :full_path, GraphQL::Types::ID,
        null: false,
        description: 'Full path of the project.'
    end
  end
  # rubocop: enable Graphql/AuthorizeTypes
end
