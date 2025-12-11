# frozen_string_literal: true

module Ci
  class BulkDeleteExpiredJobArtifactsWorker
    include ApplicationWorker
    include LimitedCapacity::Worker
    include ::Gitlab::LoopHelpers

    idempotent!
    data_consistency :sticky
    feature_category :job_artifacts

    BATCH_SIZE = 100
    LOOP_LIMIT = 500
    LOOP_TIMEOUT = 5.minutes

    # TTL for the backup lock - should be longer than LOOP_TIMEOUT
    # This is a safety net in case the worker crashes without cleanup
    PARTITION_LOCK_TTL = 10.minutes

    def self.max_running_jobs_limit
      if Feature.enabled?(:bulk_delete_job_artifacts_high_concurrency, :instance)
        10
      else
        5
      end
    end

    def perform_work
      partition = claim_partition
      return unless partition

      removed_artifacts_count = 0

      begin
        loop_until(timeout: LOOP_TIMEOUT, limit: LOOP_LIMIT) do
          artifacts = get_artifacts(partition)
          break if artifacts.empty?

          service_response = destroy_batch(artifacts)
          removed_artifacts_count += service_response[:destroyed_artifacts_count]
        end
      ensure
        release_partition(partition)
      end

      log_extra_metadata_on_done(:destroyed_job_artifacts_count, removed_artifacts_count)
      log_extra_metadata_on_done(:partition, partition)
    end

    def remaining_work_count
      Ci::JobArtifact.expired_before(Time.current).non_trace.artifact_unlocked.exists? ? 999 : 0
    end

    def max_running_jobs
      self.class.max_running_jobs_limit
    end

    private

    def get_artifacts(partition)
      Ci::JobArtifact
        .expired_before(Time.current)
        .non_trace
        .artifact_unlocked
        .where('MOD(project_id + job_id, ?) = ?', partition_count, partition) # rubocop:disable CodeReuse/ActiveRecord -- specific to cron worker
        .limit(BATCH_SIZE)
    end

    def destroy_batch(artifacts)
      Ci::JobArtifacts::DestroyBatchService.new(artifacts, skip_projects_on_refresh: true).execute
    end

    # Claims a partition using the reliable queue pattern with TTL backup lock
    def claim_partition
      with_redis do |redis|
        # Atomically move partition from queue to processing list
        partition = redis.lmove(queue_key, processing_key, :left, :right)
        break unless partition

        partition = partition.to_i

        # Set backup TTL lock - this auto-expires if worker crashes without cleanup
        # CronWorker checks this lock before recovering "stuck" partitions
        redis.set(partition_lock_key(partition), Time.current.to_i, ex: PARTITION_LOCK_TTL.to_i)

        partition
      end
    end

    # Releases partition back to queue and cleans up
    def release_partition(partition)
      with_redis do |redis|
        redis.multi do |tx|
          tx.lrem(processing_key, 1, partition.to_s)
          tx.del(partition_lock_key(partition))
          tx.rpush(queue_key, partition)
        end
      end
    end

    def queue_key
      Ci::ScheduleBulkDeleteJobArtifactCronWorker::QUEUE_KEY
    end

    def processing_key
      Ci::ScheduleBulkDeleteJobArtifactCronWorker::PROCESSING_KEY
    end

    def partition_lock_key(partition)
      "#{Ci::ScheduleBulkDeleteJobArtifactCronWorker::PARTITION_LOCK_KEY_PREFIX}#{partition}"
    end

    def partition_count
      Ci::ScheduleBulkDeleteJobArtifactCronWorker::PARTITION_COUNT
    end

    def with_redis(&)
      Gitlab::Redis::SharedState.with(&) # rubocop:disable CodeReuse/ActiveRecord -- no AR
    end
  end
end
