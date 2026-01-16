# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillProjectIdForTestBackfillNotifications < BatchedMigrationJob
      operation_name :backfill_project_id_for_test_backfill_notifications
      feature_category :database

      def perform
        each_sub_batch do |sub_batch|
          # Get a random project ID to use for backfilling
          # In a real scenario, you'd have logic to determine the correct project_id
          project_id = Project.first&.id

          next unless project_id

          # Update records that don't have a project_id
          sub_batch.where(project_id: nil).update_all(project_id: project_id)
        end
      end
    end
  end
end
