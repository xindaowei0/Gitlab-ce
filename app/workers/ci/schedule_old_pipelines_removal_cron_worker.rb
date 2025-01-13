# frozen_string_literal: true

module Ci
  class ScheduleOldPipelinesRemovalCronWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- does not perform work scoped to a context

    urgency :low
    idempotent!
    deduplicate :until_executed, including_scheduled: true
    feature_category :continuous_integration
    data_consistency :sticky

    PROJECTS_LIMIT = 1_000
    LAST_PROCESSED_REDIS_KEY = 'ci_old_pipelines_removal_last_processed_project_id{}'
    REDIS_EXPIRATION_TIME = 2.hours.to_i
    QUEUE_KEY = 'ci_old_pipelines_removal_project_ids_queue{}'

    def perform
      return if Feature.disabled?(:ci_delete_old_pipelines, :instance, type: :beta)

      limit = PROJECTS_LIMIT - queued_entries_count
      project_ids = fetch_next_project_ids(limit)
      queue_projects_for_processing(project_ids)
      remove_last_processed_id if project_ids.empty? || project_ids.size < limit

      Ci::DestroyOldPipelinesWorker.perform_with_capacity
    end

    private

    # rubocop: disable CodeReuse/ActiveRecord -- Specific logic
    def fetch_next_project_ids(limit)
      queue = []
      start_at = last_processed_id
      lateral_query = Ci::Pipeline
        .select(:project_id)
        .where('p_ci_pipelines.project_id = project_cutoffs.project_id')
        .where('p_ci_pipelines.created_at < project_cutoffs.cutoff_timestamp::timestamp')
        .limit(1)
        .to_sql

      loop do
        inputs = ProjectCiCdSetting
          .configured_to_delete_old_pipelines
          .for_project(start_at..)
          .order_project_id_asc
          .limit(100)
          .pluck(:project_id, :delete_pipelines_in_seconds)
          .map { |id, time| [id, time.seconds.ago] }

        values_list = Arel::Nodes::ValuesList.new(inputs).to_sql
        values = "SELECT v.project_id, v.cutoff_timestamp FROM(#{values_list}) v(project_id, cutoff_timestamp)"
        cte = Gitlab::SQL::CTE.new('project_cutoffs', values)

        project_ids = Ci::Pipeline
          .with(cte.to_arel)
          .from("project_cutoffs INNER JOIN LATERAL (#{lateral_query}) pipelines ON true")
          .pluck("project_cutoffs.project_id")

        queue.concat(project_ids)
        start_at = project_ids.last
        break if project_ids.empty? || queue.size >= limit || queue.include?(start_at)
      end

      queue
    end
    # rubocop: enable CodeReuse/ActiveRecord

    def queued_entries_count
      with_redis do |redis|
        redis.llen(QUEUE_KEY).to_i
      end
    end

    def queue_projects_for_processing(ids)
      return if ids.empty?

      with_redis do |redis|
        redis.pipelined do |pipeline|
          pipeline.rpush(QUEUE_KEY, ids)
          pipeline.set(LAST_PROCESSED_REDIS_KEY, ids.last, ex: REDIS_EXPIRATION_TIME)
        end
      end
    end

    def last_processed_id
      with_redis do |redis|
        redis.get(LAST_PROCESSED_REDIS_KEY).to_i
      end
    end

    def remove_last_processed_id
      with_redis do |redis|
        redis.del(LAST_PROCESSED_REDIS_KEY)
      end
    end

    def with_redis(&)
      Gitlab::Redis::SharedState.with(&) # rubocop:disable CodeReuse/ActiveRecord -- not AR
    end
  end
end
