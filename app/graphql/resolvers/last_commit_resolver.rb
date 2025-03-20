# frozen_string_literal: true

module Resolvers
  class LastCommitResolver < BaseResolver
    type Types::Repositories::CommitType, null: true

    calls_gitaly!

    argument :path, GraphQL::Types::String,
      required: false,
      default_value: '', # root of the repository
      description: 'Path to get the last commit for. Default value is the root of the repository.'

    argument :ref, GraphQL::Types::String,
      required: false,
      description: 'Commit ref to get the last commit for. Default value is HEAD.'

    argument :ref_type, Types::RefTypeEnum,
      required: false,
      description: 'Type of ref.'

    alias_method :repository, :object

    def resolve(**args)
      # Ensure merge commits can be returned by sending nil to Gitaly instead of '/'
      path = args[:path] == '/' ? nil : args[:path]
      commit = Gitlab::Git::Commit.last_for_path(repository,
        ExtractsRef::RefExtractor.qualify_ref(args[:ref], args[:ref_type]), path, literal_pathspec: true)

      ::Commit.new(commit, repository.project) if commit
    end
  end
end
