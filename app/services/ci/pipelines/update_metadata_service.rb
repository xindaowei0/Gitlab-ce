# frozen_string_literal: true

module Ci
  module Pipelines
    class UpdateMetadataService
      def initialize(pipeline, params)
        @pipeline = pipeline
        @params = params
      end

      def execute
        return archived_error if pipeline.archived?

        metadata = pipeline.pipeline_metadata

        metadata = pipeline.build_pipeline_metadata(project: pipeline.project) if metadata.nil?

        params[:name] = params[:name].strip if params.key?(:name)

        if metadata.update(params)
          ServiceResponse.success(message: 'Pipeline metadata was updated', payload: pipeline)
        else
          ServiceResponse.error(message: 'Failed to update pipeline', payload: metadata.errors.full_messages,
            reason: :bad_request)
        end
      end

      private

      attr_reader :pipeline, :params

      def archived_error
        ServiceResponse.error(message: 'Archived pipelines cannot be updated.')
      end
    end
  end
end
