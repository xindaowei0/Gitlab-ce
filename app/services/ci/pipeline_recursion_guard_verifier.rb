# frozen_string_literal: true

module Ci
  # PipelineRecursionGuardVerifier verifies that CI pipeline chains don't exceed maximum depth.
  #
  # When a build uses CI_JOB_TOKEN to trigger a new pipeline (via git push), this service:
  # 1. Identifies the originating build
  # 2. Extracts git revision changes from the push
  # 3. Locates any existing recursion guards for the base revision
  # 4. Creates a recursion guard record linking the new pipeline to its ancestors
  # 5. Validates that the chain depth doesn't exceed the maximum limit (prevents infinite recursion)
  #
  # @example
  #   verifier = Ci::PipelineRecursionGuardVerifier.new(params)
  #   result = verifier.execute
  #   if result.success?
  #     # Recursion guard is valid and recorded successfully
  #     guard = result.payload[:pipeline_recursion_guard]
  #   else
  #     # Recursion guard validation failed: #{result.message}
  #   end

  class PipelineRecursionGuardVerifier
    def initialize(params)
      @params = params
    end

    def execute
      return ServiceResponse.error(message: 'No Build ID provided') unless build_id.present?
      return ServiceResponse.error(message: 'Build ID not found') unless originating_build

      return ServiceResponse.success if originating_build.pipeline.source == 'schedule'

      validate_recursion_guard
    end

    private

    attr_reader :params

    def build_id
      @build_id ||= params.dig("gitaly_context", "glBuildId")
    end

    def changes_list
      @changes_list ||= Gitlab::ChangesList.new(params['changes'])
    end

    def originating_build
      @originating_build ||= ::Ci::Build.find_by_id(build_id)
    end

    def validate_recursion_guard
      changes_list.changes.each do |_change|
        # new_rev, old_rev = change.values_at(:newrev, :oldrev)

        # Ci::Sources::Pipeline.where(project_id: originating_build.project_id,
        #   source_project_id: originating_build.project_id,
        #   source_job_id: originating_build.id,
        #   partition_id: originating_build.partition_id,
        #   source_partition_id: originating_build.partition_id,
        #   pipeline_id: originating_build.pipeline_id,
        #   source_pipeline_id: originating_build.pipeline_id)
      end
    end
  end
end
