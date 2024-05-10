# frozen_string_literal: true

module Mutations
  module Projects
    class BlobsRemove < BaseMutation
      graphql_name 'projectBlobsRemove'

      include FindsProject

      SOMETHING_WENT_WRONG = <<~ERROR
        Something went wrong while removing the blobs, please try again.
      ERROR

      EMPTY_BLOBS_OIDS_ARG = <<~ERROR
        Argument 'blobOids' on InputObject 'projectBlobsRemoveInput' is required. Expected type [String!]!
      ERROR

      authorize :admin_project

      argument :project_path, GraphQL::Types::ID,
        required: true,
        description: 'Full path of the project to replace.'

      argument :blob_oids, [GraphQL::Types::String],
        required: true,
        description: 'List of blob oids.',
        prepare: ->(blob_oids, _ctx) do
          blob_oids.reject!(&:blank?)

          break blob_oids if blob_oids.present?

          raise GraphQL::ExecutionError, EMPTY_BLOBS_OIDS_ARG
        end

      def resolve(project_path:, blob_oids:)
        project = authorized_find!(project_path)

        begin
          project.set_repository_read_only!
          client = Gitlab::GitalyClient::CleanupService.new(project.repository)
          client.rewrite_history(blobs: blob_oids)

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
