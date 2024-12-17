# frozen_string_literal: true

module Types
  # rubocop: disable Graphql/AuthorizeTypes -- TODO
  class TagType < BaseObject # rubocop:disable Gitlab/BoundedContexts -- Will be moved in follow-up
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
      null: true, resolver: Resolvers::Repositories::RefCommitResolver,
      description: 'Commit for the tag.'
  end
  # rubocop: enable Graphql/AuthorizeTypes
end
