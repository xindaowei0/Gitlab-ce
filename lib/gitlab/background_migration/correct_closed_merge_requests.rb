# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class CorrectClosedMergeRequests < BatchedMigrationJob
      operation_name :correct_merged_mrs_that_were_closed # This is used as the key on collecting metrics

      scope_to ->(relation) do
        relation.where(state_id: MergeRequest.available_states[:closed])
          .joins("JOIN merge_request_metrics ON (merge_requests.id = merge_request_metrics.merge_request_id)")
          .where.not(merge_request_metrics: { merged_at: nil })
      end

      feature_category :code_review_workflow

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.update_all(state_id: MergeRequest.available_states[:merged])
        end
      end
    end
  end
end
