# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillComplianceViolationNullTargetProjectIds < BatchedMigrationJob
      operation_name :backfill_compliance_violations_target_project_ids
      feature_category :compliance_management

      def perform
        each_sub_batch do |sub_batch|
          update_nil_target_project_ids(sub_batch)
        end
      end

      def update_nil_target_project_ids(batch)
        occurrences = batch.where(target_project_id: nil)

        return if occurrences.blank?

        occurrences.each do |cv|
          target_project_id = cv.merge_request&.target_project_id

          unless target_project_id
            raise StandardError,
              "Missing relational project_id for ComplianceViolation(id:#{cv.id})"
          end

          cv.update_column(:target_project_id, target_project_id)
        end
      end
    end
  end
end
