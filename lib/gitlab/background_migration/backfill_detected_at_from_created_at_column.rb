# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillDetectedAtFromCreatedAtColumn < BatchedMigrationJob
      operation_name :backfill_vulnerabilities_detected_at
      scope_to ->(relation) { relation.where(detected_at: nil) }
      feature_category :vulnerability_management

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.update_all('detected_at = created_at')
        end
      end
    end
  end
end
