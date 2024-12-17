# frozen_string_literal: true

module Types
  module Repositories
    # rubocop: disable Graphql/AuthorizeTypes -- TODO
    class TagType < BaseObject
      graphql_name 'Tag'

      field :name,
        GraphQL::Types::String,
        null: false,
        description: 'Name of the tag.'

      field :message,
        GraphQL::Types::String,
        null: true,
        description: 'Tagging message.'

      field :commit, Types::CommitType,
        null: true, resolver: Resolvers::BranchCommitResolver,
        description: 'Commit for the tag.'
    end
    # rubocop: enable Graphql/AuthorizeTypes
  end
end
