# frozen_string_literal: true

module Ci
  class DestroyOldPipelinesService
    include Gitlab::Utils::StrongMemoize

    STATUSES = Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES +
      [(Ci::Pipeline::AVAILABLE_STATUSES - Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES)]

    # Maps each status to its cache key. Completed statuses get individual cache keys
    # for granular tracking, while non-completed statuses share 'other' since they have
    # fewer old pipelines and can be processed together efficiently.
    CACHE_KEYS_BY_STATUSES = STATUSES.index_with do |status|
      Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES.include?(status) ? status : 'other'
    end

    BATCH_SIZE = 50
    CacheAndPipelinesResult = Struct.new(:cutoff_timestamp, :pipelines)

    def initialize(project:)
      @project = project
      @cache_by_status = cutoff_cache.read # returns {} when there is no existing cache data
      @destroyable_pipelines = []
    end

    def execute
      re_enqueue = false
      STATUSES.each do |status|
        last_processed_timestamp = cache_by_status[cache_key(status)]

        # Skip if already processed beyond the cutoff time
        next if last_processed_timestamp && last_processed_timestamp >= deletion_cutoff_time

        cache_and_pipelines_result = find_destroyable_pipelines_and_checkpoint(status, last_processed_timestamp)

        destroyable_pipelines.concat(cache_and_pipelines_result.pipelines)
        cache_by_status[cache_key(status)] = cache_and_pipelines_result.cutoff_timestamp

        re_enqueue = true if cache_and_pipelines_result.pipelines.size >= BATCH_SIZE
      end

      if destroyable_pipelines.present?
        Ci::DestroyPipelineService.new(project, nil).unsafe_execute(destroyable_pipelines, skip_cancel: true)
      end

      cutoff_cache.write(cache_by_status)

      ServiceResponse.success(
        payload: {
          pipelines: destroyable_pipelines,
          re_enqueue: re_enqueue
        }
      )
    end

    private

    attr_reader :project, :cache_by_status, :destroyable_pipelines

    def find_destroyable_pipelines_and_checkpoint(status, last_processed_timestamp)
      scope = pipelines_scope(status: status, created_after: last_processed_timestamp)
      iterator = Gitlab::Pagination::Keyset::Iterator.new(scope: scope)

      new_destroyable_pipelines = []
      last_pipeline_timestamp = deletion_cutoff_time

      iterator.each_batch(of: BATCH_SIZE) do |pipelines|
        new_destroyable_pipelines.concat(filter_pipelines(pipelines))
        last_pipeline_timestamp = pipelines.last.created_at

        # Stop if we have enough destroyable pipelines OR reached cutoff
        break if new_destroyable_pipelines.size >= BATCH_SIZE || last_pipeline_timestamp >= deletion_cutoff_time
      end

      CacheAndPipelinesResult.new(last_pipeline_timestamp, new_destroyable_pipelines)
    end

    def filter_pipelines(pipelines)
      pipelines.reject do |pipeline|
        (skip_protected_pipelines? && pipeline.protected?) ||
          (skip_locked_pipelines? && !pipeline.unlocked?)
      end
    end

    def cutoff_cache
      @cutoff_cache ||= ::Ci::RetentionPolicies::PipelineDeletionCutoffCache.new(project: project)
    end

    def skip_protected_pipelines?
      Feature.enabled?(:ci_skip_old_protected_pipelines, project.root_namespace, type: :wip)
    end
    strong_memoize_attr :skip_protected_pipelines?

    def skip_locked_pipelines?
      Feature.enabled?(:ci_skip_locked_pipelines, project.root_namespace, type: :wip)
    end
    strong_memoize_attr :skip_locked_pipelines?

    def pipelines_scope(status:, created_after:)
      pipelines = Ci::Pipeline.for_project(project.id).for_status(status).created_before(deletion_cutoff_time)
      pipelines = pipelines.created_on_or_after(created_after) if created_after

      pipelines.order_created_at_asc_id_asc
    end

    # memoized this as we use this in multiple places and not to change the time in each place
    def deletion_cutoff_time
      @deletion_cutoff_time ||= project.ci_delete_pipelines_in_seconds.seconds.ago
    end

    def cache_key(status)
      CACHE_KEYS_BY_STATUSES[status]
    end
  end
end
