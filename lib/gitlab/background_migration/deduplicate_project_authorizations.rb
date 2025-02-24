# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class DeduplicateProjectAuthorizations < BatchedMigrationJob
      cursor :user_id, :project_id, :access_level
      operation_name :deduplicate
      feature_category :user_management

      def perform
        each_sub_batch do |batch|
          batch.each do |row|
            dedup(row.project_id, row.user_id)
          end
        end
      end

      private

      def dedup(project_id, user_id)
        auth_records = ProjectAuthorization
                         .where(project_id: project_id, user_id: user_id)
                         .order(access_level: :asc)
                         .to_a

        ApplicationRecord.transaction do
          # Keep the lowest access level and destroy the rest.
          auth_records[1..].each do |record|
            ProjectAuthorization
              .where(
                project_id: record.project_id,
                user_id: record.user_id,
                access_level: record.access_level
              ).delete_all
          end
        end
      end
    end
  end
end
