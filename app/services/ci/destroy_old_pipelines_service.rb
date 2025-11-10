# frozen_string_literal: true

module Ci
  class DestroyOldPipelinesService
    STATUSES = Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES +
      [(Ci::Pipeline::AVAILABLE_STATUSES - Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES)]

    CACHE_KEYS_BY_STATUSES = STATUSES.index_with do |status|
      Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES.include?(status) ? status : 'other'
    end

    BATCH_SIZE = 50

    def initialize(project:)
      @project = project
      @cache_by_status = cutoff_cache.read || {}
      @destroyable_pipelines = []
      @skip_protected_pipeline = skip_protected_pipelines?
      @skip_locked_pipeline = skip_locked_pipelines?
    end

    def execute
      STATUSES.each do |status|
        last_processed_timestamp = cache_by_status[cache_key(status)]

        # if cached timestamp is greater than configured cut off timestamp, skip it
        next if last_processed_timestamp && last_processed_timestamp >= config_time_ago

        cache_value, pipelines = find_new_cache_value_and_pipelines(status, last_processed_timestamp)

        destroyable_pipelines.concat(pipelines)
        cache_by_status[cache_key(status)] = cache_value
      end

      if destroyable_pipelines.present?
        Ci::DestroyPipelineService.new(project, nil).unsafe_execute(destroyable_pipelines,
          skip_cancel: true)
      end

      cutoff_cache.write(values: cache_by_status)

      ServiceResponse.success(
        payload: {
          pipelines: destroyable_pipelines
        }
      )
    end

    private

    attr_reader :project, :cache_by_status, :destroyable_pipelines,
      :skip_protected_pipeline, :skip_locked_pipeline

    def find_new_cache_value_and_pipelines(status, last_processed_timestamp)
      scope = pipelines_scope(status: status, created_after: last_processed_timestamp)
      iterator = Gitlab::Pagination::Keyset::Iterator.new(scope: scope)

      result = [config_time_ago, []]

      iterator.each_batch(of: BATCH_SIZE) do |pipelines|
        filtered_pipelines = filter_pipelines(pipelines)

        if filtered_pipelines.present?
          result = [filtered_pipelines.last.created_at, filtered_pipelines]
          break
        elsif pipelines.last.created_at >= config_time_ago
          result = [pipelines.last.created_at, filtered_pipelines]
          break
        end
      end
      result
    end

    def filter_pipelines(pipelines)
      pipelines.reject do |pipeline|
        (skip_protected_pipeline && pipeline.protected?) ||
          (skip_locked_pipeline && !pipeline.unlocked?)
      end
    end

    def cutoff_cache
      @cutoff_cache ||= ::Ci::RetentionPolicies::PipelineDeletionCutoffCache.new(project: project)
    end

    def skip_protected_pipelines?
      Feature.enabled?(:ci_skip_old_protected_pipelines, project.root_namespace, type: :wip)
    end

    def skip_locked_pipelines?
      Feature.enabled?(:ci_skip_locked_pipelines, project.root_namespace, type: :wip)
    end

    def pipelines_scope(status:, created_after:)
      pipelines = Ci::Pipeline.for_project(project.id).for_status(status).created_before(config_time_ago)
      pipelines = pipelines.created_on_or_after(created_after) if created_after

      pipelines.order_created_at_asc_id_asc
    end

    # memoized this as we use this in multiple places and not to change the time in each place
    def config_time_ago
      @config_time_ago ||= project.ci_delete_pipelines_in_seconds.seconds.ago
    end

    def cache_key(status)
      CACHE_KEYS_BY_STATUSES[status]
    end
  end
end
