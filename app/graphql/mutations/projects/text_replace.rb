# frozen_string_literal: true

module Mutations
  module Projects
    class TextReplace < BaseMutation
      graphql_name 'projectTextReplace'

      include FindsProject

      SOMETHING_WENT_WRONG = <<~ERROR
        Something went wrong while substituting the replacements, please try again.
      ERROR

      EMPTY_TEXT_ARG = <<~ERROR
        Argument 'replacements' on InputObject 'projectTextReplaceInput' is required. Expected type [String!]!
      ERROR

      authorize :admin_project

      argument :project_path, GraphQL::Types::ID,
        required: true,
        description: 'Full path of the project to replace.'

      argument :replacements, [GraphQL::Types::String],
        required: true,
        description: 'List of text replacements.',
        prepare: ->(replacements, _ctx) do
          break replacements if replacements.tap { |replacement| replacement.reject!(&:blank?) }.present?

          raise GraphQL::ExecutionError, EMPTY_TEXT_ARG
        end

      def resolve(project_path:, replacements:)
        project = authorized_find!(project_path)

        begin
          project.set_repository_read_only!
          client = Gitlab::GitalyClient::CleanupService.new(project.repository)
          client.rewrite_history(redactions: replacements)

          { errors: [] }
        rescue StandardError
          { errors: [SOMETHING_WENT_WRONG] }
        ensure
          project.set_repository_writable!
        end
      end
    end
  end
end
