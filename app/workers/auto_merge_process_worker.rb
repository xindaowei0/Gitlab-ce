# frozen_string_literal: true

class AutoMergeProcessWorker # rubocop:disable Scalability/IdempotentWorker
  include ApplicationWorker

  data_consistency :sticky

  sidekiq_options retry: 3

  queue_namespace :auto_merge
  feature_category :continuous_delivery
  worker_resource_boundary :cpu

  def perform(options)
    Ci::Pipeline.find_by_id(options[:pipeline_id]).try do |pipeline|
      # Ci::Pipeline#all_merge_requests is a relatively heavy query with multiple joins
      # Execute it on a replica, if available, before making any write
      # queries that switch back to the primary database.
      pipeline.all_merge_requests.with_auto_merge_enabled do |merge_request|
        AutoMergeService.new(merge_request.project, merge_request.merge_user).process(merge_request)
      end
    end

    MergeRequest.find_by_id(options[:merge_request_id]).try do |merge_request|
      AutoMergeService.new(merge_request.project, merge_request.merge_user).process(merge_request)
    end
  end
end
