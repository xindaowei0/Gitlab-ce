# frozen_string_literal: true

module Resolvers
  module Ci
    module PipelineCreation
      class RequestResolver < BaseResolver
        include Gitlab::Graphql::Authorize::AuthorizeResource
        include ResolvesProject

        type Types::Ci::PipelineCreation::RequestType, null: true
        description 'Get information about an asynchronous pipeline creation request'

        authorize :create_pipeline

        argument :project_path, GraphQL::Types::ID,
          required: true,
          description: 'Full path of the project.'

        argument :request_id, GraphQL::Types::String,
          required: true,
          description: 'ID of the pipeline creation request.'

        def resolve(project_path:, request_id:)
          project = authorized_find!(project_path: project_path)

          ::Ci::PipelineCreation::Requests.get_request(project, request_id)
        end

        private

        def find_object(project_path:)
          resolve_project(full_path: project_path)
        end
      end
    end
  end
end
