# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillCiPendingBuildsPlanNameUid < BatchedMigrationJob
      operation_name :backfill_ci_pending_builds_plan_name_uid
      feature_category :continuous_integration

      def perform
        # Fetch plan_id -> plan_name_uid mapping from main database
        # This avoids cross-database JOIN issues between CI and main databases
        plan_mapping = ApplicationRecord.connection.select_rows(
          "SELECT id, plan_name_uid FROM plans WHERE plan_name_uid IS NOT NULL"
        ).to_h

        return if plan_mapping.empty?

        # Build CASE statement from environment-specific plan_ids
        case_statement = plan_mapping.map do |plan_id, plan_name_uid|
          "WHEN #{plan_id} THEN #{plan_name_uid}"
        end.join("\n                ")

        each_sub_batch do |sub_batch|
          connection.execute(
            <<~SQL
              UPDATE ci_pending_builds
              SET plan_name_uid = CASE plan_id
                #{case_statement}
              END
              WHERE ci_pending_builds.id IN (#{sub_batch.select(:id).to_sql})
                AND ci_pending_builds.plan_name_uid IS NULL
                AND ci_pending_builds.plan_id IS NOT NULL
            SQL
          )
        end
      end
    end
  end
end
