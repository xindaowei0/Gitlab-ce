# frozen_string_literal: true

module Mutations
  module Ci
    module Pipeline
      class Retry < Base
        graphql_name 'PipelineRetry'

        field :pipeline,
          Types::Ci::PipelineType,
          null: true,
          description: 'Pipeline after mutation.'

        authorize :update_pipeline

        def resolve(id:)
          pipeline = authorized_find!(id: id)

          service_response = Ci::Pipelines::ModificationService
            .new(pipeline, current_user)
            .retry_all_failed_jobs

          {
            pipeline: pipeline,
            errors: errors_on_object(pipeline) + service_response.errors
          }
        end
      end
    end
  end
end
