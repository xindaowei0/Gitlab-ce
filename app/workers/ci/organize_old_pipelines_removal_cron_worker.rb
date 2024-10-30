# frozen_string_literal: true

module Ci
  class OrganizeOldPipelinesRemovalCronWorker
    include ApplicationWorker
    include CronjobQueue

    data_consistency :sticky
    feature_category :continuous_integration
    urgency :low
    idempotent!
    deduplicate :until_executed, including_scheduled: true

    ITERATIONS = 10
    BATCH_SIZE = 100
    LAST_PROCESSED_REDIS_KEY = 'last_processed_project_setting_id_for_old_pipelines_removal'
    REDIS_EXPIRATION_TIME = 2.hours.to_i

    def perform
      relation = ProjectCiCdSetting
        .id_in(last_processed_id..)
        .configured_to_delete_old_pipelines
        .with_project
      forced_exit = false

      relation.each_batch(of: BATCH_SIZE) do |batch, index|
        enqueue_work(batch, index)
        save_last_processed_id(batch.last.id)

        if index >= ITERATIONS
          forced_exit = true
          break
        end
      end

      reset_last_processed_id unless forced_exit
    end

    def enqueue_work(batch, index)
      Ci::DestroyOldPipelinesWorker.bulk_perform_in_with_contexts(
        3 * index.next,
        batch,
        arguments_proc: ->(setting) { setting.project_id },
        context_proc: ->(setting) { { project: setting.project } }
      )
    end

    def save_last_processed_id(id)
      with_redis do |redis|
        redis.set(LAST_PROCESSED_REDIS_KEY, id, ex: REDIS_EXPIRATION_TIME)
      end
    end

    def last_processed_id
      with_redis do |redis|
        redis.get(LAST_PROCESSED_REDIS_KEY).to_i
      end
    end

    def reset_last_processed_id
      with_redis do |redis|
        redis.del(LAST_PROCESSED_REDIS_KEY)
      end
    end

    def with_redis(&)
      Gitlab::Redis::SharedState.with(&) # rubocop:disable CodeReuse/ActiveRecord -- not AR
    end
  end
end
