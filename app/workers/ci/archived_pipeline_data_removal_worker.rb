# frozen_string_literal: true

module Ci
  class ArchivedPipelineDataRemovalWorker
    include ApplicationWorker
    include CronjobChildWorker
    include LimitedCapacity::Worker
    include Gitlab::Utils::StrongMemoize

    feature_category :continuous_integration
    idempotent!
    data_consistency :sticky
    deduplicate :until_executed, including_scheduled: true

    defer_on_database_health_signal :gitlab_ci, [:p_ci_pipelines, :p_ci_builds, :p_ci_builds_metadata], 10.minutes

    QUEUE_KEY = 'ci_archived_pipelines_data_removal_ids_queue{}'

    def perform_work(*_)
      return unless pipeline

      processable_ids.each_slice(1000) do |ids|
        Ci::BuildMetadata.in_partition(partition_id).where(build_id: ids).update_all(config_options: nil, config_variables: nil)
      end
    end

    private

    def processable_ids
      Ci::Processable.in_partition(partition_id).in_pipelines(pipeline).pluck_primary_key
    end

    def partition_id
      pipeline.partition_id
    end

    def pipeline
      queued_pipeline_id && Ci::Pipeline.find(queued_pipeline_id)
    end
    strong_memoize_attr :pipeline

    def queued_pipeline_id
      Gitlab::Redis::SharedState.with do |redis|
        redis.lpop(QUEUE_KEY)
      end
    end
    strong_memoize_attr :queued_pipeline_id

    def max_running_jobs
      return 10 if ::Feature.enabled?(:ci_clear_archived_pipeline_data_high, type: :ops)
      return 5  if ::Feature.enabled?(:ci_clear_archived_pipeline_data_medium, type: :ops)

      1
    end

    def remaining_work_count(*_)
      Gitlab::Redis::SharedState.with do |redis|
        redis.llen(QUEUE_KEY).to_i
      end
    end
  end
end
