# frozen_string_literal: true

module Ci
  class ScheduleBulkDeleteJobArtifactCronWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext -- does not perform work scoped to a context

    idempotent!
    feature_category :job_artifacts
    data_consistency :sticky

    # Hash tag {bulk_delete_artifacts} ensures keys map to same Redis Cluster slot
    # This is required for LMOVE to work across these keys
    QUEUE_KEY = "{bulk_delete_artifacts}:queue"
    PROCESSING_KEY = "{bulk_delete_artifacts}:processing"
    PARTITION_LOCK_KEY_PREFIX = "{bulk_delete_artifacts}:lock:"

    # Fixed partition count - must NEVER change once in production
    PARTITION_COUNT = 10_000

    def perform
      return unless Feature.enabled?(:bulk_delete_job_artifacts, :instance)

      recover_stuck_partitions
      ensure_all_partitions_exist

      Ci::BulkDeleteExpiredJobArtifactsWorker.perform_with_capacity
    end

    private

    # Recovers partitions stuck in processing list whose locks have expired
    # Lock expiry means the worker crashed without cleanup
    def recover_stuck_partitions
      with_redis do |redis|
        processing_partitions = redis.lrange(PROCESSING_KEY, 0, -1).map(&:to_i)

        processing_partitions.each do |partition|
          # If lock still exists, worker is still active (or recently crashed within TTL)
          next if redis.exists?(partition_lock_key(partition)) # rubocop:disable CodeReuse/ActiveRecord -- no AR

          # Lock expired = worker crashed without cleanup, recover the partition
          redis.multi do |tx|
            tx.lrem(PROCESSING_KEY, 1, partition.to_s)
            tx.rpush(QUEUE_KEY, partition)
          end
        end
      end
    end

    # Ensures all partitions exist in either queue or processing list
    # Handles initial setup, Redis flush, and edge cases
    def ensure_all_partitions_exist
      with_redis do |redis|
        queued = redis.lrange(QUEUE_KEY, 0, -1).map(&:to_i).to_set
        processing = redis.lrange(PROCESSING_KEY, 0, -1).map(&:to_i).to_set

        existing = queued + processing
        missing = (0...PARTITION_COUNT).to_set - existing

        redis.rpush(QUEUE_KEY, missing.to_a.sort) if missing.any?
      end
    end

    def partition_lock_key(partition)
      "#{PARTITION_LOCK_KEY_PREFIX}#{partition}"
    end

    def with_redis(&)
      Gitlab::Redis::SharedState.with(&) # rubocop:disable CodeReuse/ActiveRecord -- no AR
    end
  end
end
