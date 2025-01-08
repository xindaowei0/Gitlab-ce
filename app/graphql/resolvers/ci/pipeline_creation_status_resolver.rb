# frozen_string_literal: true

module Resolvers
  module Ci
    class PipelineCreationStatusResolver < BaseResolver
      type Types::Ci::PipelineCreationStatusType, null: true
      description 'Get status of an asynchronous pipeline creation request'

      include ResolvesProject

      argument :project_path, GraphQL::Types::ID,
        required: true,
        description: 'Full path of the project.'

      argument :request_id, GraphQL::Types::String,
        required: true,
        description: 'ID of the pipeline creation request.'

      def resolve(project_path:, request_id:)
        project = authorized_find!(project_path: project_path)
        request = ::Ci::PipelineCreation::Requests.get_request(project, request_id)
        return unless request

        {
          status: request['status'],
          pipeline_id: request['pipeline_id'],
          error: request['error']
        }
      end

      private

      def find_object(project_path:)
        resolve_project(full_path: project_path)
      end
    end
  end
end
