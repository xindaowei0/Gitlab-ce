# frozen_string_literal: true

module Ci
  class DestroyPipelineService < BaseService
    def execute(pipeline)
      raise Gitlab::Access::AccessDeniedError unless can?(current_user, :destroy_pipeline, pipeline)

      expire_cache(pipeline)
      cancel_jobs(pipeline)

      # The pipeline, the builds, job and pipeline artifacts all get destroyed here.
      # Ci::Pipeline#destroy triggers fast destroy on job_artifacts and
      # build_trace_chunks to remove the records and data stored in object storage.
      # ci_builds records are deleted using ON DELETE CASCADE from ci_pipelines
      #
      pipeline.reset.destroy!

      ServiceResponse.success(message: 'Pipeline not found')
    rescue ActiveRecord::RecordNotFound
      ServiceResponse.error(message: 'Pipeline not found')
    end

    def unsafe_batch_execute(pipelines)
      # rubocop:disable Style/CombinableLoops -- split read/write requests for DB performance
      # only read requests here, should go to a replica
      pipelines.each { |pipeline| expire_cache(pipeline) }

      # possibly some writes, but mostly only reads for old pipelines
      pipelines.each { |pipeline| cancel_jobs(pipeline) }

      # guaranteed write requests
      # bulk reload records in case we're dealing with stale data from job canceling
      pipelines
        .group_by(&:partition_id)
        .transform_values { |pipelines| pipelines.map(&:id) }
        .map { |partition_id, ids| ::Ci::Pipeline.in_partition(partition_id).id_in(ids) }
        .reduce(:or)
        .each { |pipeline| destroy_records(pipeline) }

      ServiceResponse.error(message: 'Pipeline not found')
      # rubocop:enable Style/CombinableLoops
    end

    private

    def expire_cache(pipeline)
      ::Ci::ExpirePipelineCacheService.new.execute(pipeline, delete: true)
    end

    def cancel_jobs(pipeline)
      # ensure cancellation happens sync so we accumulate compute minutes successfully
      # before deleting the pipeline.
      ::Ci::CancelPipelineService.new(
        pipeline: pipeline,
        current_user: current_user,
        cascade_to_children: true,
        execute_async: false).force_execute
    end

    def destroy_records(pipeline)
      pipeline.destroy!
    rescue ActiveRecord::StaleObjectError
      pipeline.reset.destroy!
    rescue ActiveRecord::RecordNotFound
      # concurrent destroy, carry on
    end
  end
end

Ci::DestroyPipelineService.prepend_mod
