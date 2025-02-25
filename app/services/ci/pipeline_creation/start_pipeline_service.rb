# frozen_string_literal: true

module Ci
  module PipelineCreation
    class StartPipelineService
      attr_reader :pipeline

      def initialize(pipeline)
        @pipeline = pipeline
      end

      def execute
        ##
        # Create a persistent ref for the pipeline.
        # The pipeline ref is fetched in the jobs and deleted when the pipeline transitions to a finished state.
        ensure_persistent_ref

        Ci::UpdateBuildNamesWorker.perform_async(pipeline.id)
        Ci::ProcessPipelineService.new(pipeline).execute
      end

      private

      def ensure_persistent_ref
        return if pipeline.persistent_ref.exist?

        pipeline.persistent_ref.create
      end
    end
  end
end

::Ci::PipelineCreation::StartPipelineService.prepend_mod_with('Ci::PipelineCreation::StartPipelineService')
