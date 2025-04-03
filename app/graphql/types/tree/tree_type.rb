# frozen_string_literal: true
module Types
  module Tree
    # rubocop: disable Graphql/AuthorizeTypes
    # This is presented through `Repository` that has its own authorization
    class TreeType < BaseObject
      graphql_name 'Tree'

      present_using TreePresenter

      # Complexity 10 as it triggers a Gitaly call on each render
      field :last_commit, Types::Repositories::CommitType,
        null: true, complexity: 10, calls_gitaly: true, resolver: Resolvers::LastCommitResolver,
        description: 'Last commit for the tree.'

      field :trees, Types::Tree::TreeEntryType.connection_type, null: false,
        description: 'Trees of the tree.'

      field :submodules, Types::Tree::SubmoduleType.connection_type, null: false,
        description: 'Sub-modules of the tree.',
        calls_gitaly: true

      field :blobs, Types::Tree::BlobType.connection_type, null: false,
        description: 'Blobs of the tree.',
        calls_gitaly: true

      field :permalink_path, GraphQL::Types::String, null: true,
        description: 'Web path to tree permalink.',
        calls_gitaly: true
    end
    # rubocop: enable Graphql/AuthorizeTypes
  end
end
