# frozen_string_literal: true

module MergeRequests
  class SyncMergeDataWorker
    include ApplicationWorker

    feature_category :code_review_workflow
    deduplicate :until_executed, ttl: 5.minutes
    idempotent!
    urgency :low
    data_consistency :delayed
    defer_on_database_health_signal :gitlab_main, [:merge_requests, :merge_requests_merge_data], 1.minute

    def perform(merge_request_id)
      merge_request = MergeRequest.find_by_id(merge_request_id)

      return unless merge_request

      merge_data = merge_request.ensure_merge_data

      attributes = MergeRequest::MERGE_DATA_ATTRIBUTES.index_with do |attr|
        merge_request.read_attribute(attr)
      end

      merge_data.update!(attributes)
    end
  end
end
