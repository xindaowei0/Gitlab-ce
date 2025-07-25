# frozen_string_literal: true

module Tooling
  module CiAnalytics
    class CacheEventBuilder
      def self.build_bigquery_event(cache_data)
        base_event_data(cache_data).merge({
          job_url: ENV['CI_JOB_URL'],
          created_at: Time.now.utc.iso8601
        })
      end

      def self.build_internal_event_properties(cache_data)
        base_event_data(cache_data).merge({
          label: cache_data[:cache_result],              # hit, miss, created
          property: cache_data[:cache_type],             # ruby-gems, yarn, etc.
          value: cache_data[:duration]&.round(2)         # cache duration in seconds
        }).tap do |properties|
          # Remove BigQuery-specific fields that internal events don't need
          properties.delete(:job_url)
          properties.delete(:created_at)
        end
      end

      def self.base_event_data(cache_data)
        merge_request_iid = ENV['CI_MERGE_REQUEST_IID']
        merge_request_iid = nil if merge_request_iid.nil? || merge_request_iid.empty?

        {
          job_id: ENV['CI_JOB_ID'].to_i,
          pipeline_id: ENV['CI_PIPELINE_ID'].to_i,
          project_id: ENV['CI_PROJECT_ID'].to_i,
          merge_request_iid: merge_request_iid&.to_i,
          merge_request_target_branch: ENV['CI_MERGE_REQUEST_TARGET_BRANCH_NAME'],
          pipeline_source: ENV['CI_PIPELINE_SOURCE'],
          ref: ENV['CI_COMMIT_REF_NAME'],
          cache_key: cache_data[:cache_key],
          cache_type: cache_data[:cache_type],
          cache_operation: cache_data[:cache_operation],
          cache_result: cache_data[:cache_result],
          cache_operation_duration_seconds: cache_data[:duration],
          cache_size_bytes: cache_data[:cache_size_bytes],
          operation_command: cache_data[:operation_command],
          operation_duration_seconds: cache_data[:operation_duration],
          operation_success: cache_data[:operation_success]
        }
      end
    end
  end
end
