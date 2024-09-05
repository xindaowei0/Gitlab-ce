# frozen_string_literal: true

module MergeRequests
  class ProcessScheduledMergeWorker # rubocop:disable Scalability/IdempotentWorker -- time dependent queries can't be idempotent
    include ApplicationWorker

    data_consistency :always # rubocop:disable SidekiqLoadBalancing/WorkerDataConsistency -- this is a cronjob

    include CronjobQueue
    include ::Gitlab::ExclusiveLeaseHelpers

    LOCK_RETRY = 3
    LOCK_TTL = 5.minutes
    DELAY = 7.seconds
    BATCH_SIZE = 500

    feature_category :code_review_workflow
    worker_resource_boundary :cpu

    def perform
      in_lock(lock_key, **lock_params) do
        MergeRequest
          .with_auto_merge_enabled
          .in_merge_time
          .find_in_batches(batch_size: BATCH_SIZE).with_index do |merge_requests, index| # rubocop: disable CodeReuse/ActiveRecord -- activates because of batch_size
            enqueue_auto_merge_process_worker(merge_requests, index)
          end
      end
    end

    private

    def lock_key
      self.class.name.underscore
    end

    def lock_params
      {
        ttl: LOCK_TTL,
        retries: LOCK_RETRY
      }
    end

    def enqueue_auto_merge_process_worker(merge_requests, index)
      AutoMergeProcessWorker.bulk_perform_in_with_contexts(
        [1, index * DELAY].max,
        merge_requests,
        arguments_proc: ->(merge_request) { [merge_request.id] },
        context_proc: ->(merge_request) { { project: merge_request.project, user: merge_request.merge_user } }
      )
    end
  end
end
