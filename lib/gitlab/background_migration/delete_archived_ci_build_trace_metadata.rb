# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class DeleteArchivedCiBuildTraceMetadata < BatchedMigrationJob
      operation_name :delete_archived_ci_build_trace_metadata
      feature_category :ci_scaling

      scope_to ->(relation) { relation.where.not(archived_at: nil) }

      def perform
        each_sub_batch do |sub_batch|
          sub_batch
            .where(remote_checksum: nil)
            .or(sub_batch.where('checksum = remote_checksum'))
            .delete_all
        end
      end
    end
  end
end
