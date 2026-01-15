# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillCiRunnersAllowedPlanNameUids < BatchedMigrationJob
      operation_name :backfill_ci_runners_allowed_plan_name_uids
      feature_category :runner_core

      def perform
        # Fetch plan_id -> plan_name_uid mapping from main database
        # This avoids cross-database JOIN issues between CI and main databases
        plan_mapping = ApplicationRecord.connection.select_rows(
          "SELECT id, plan_name_uid FROM plans WHERE plan_name_uid IS NOT NULL"
        ).to_h

        return if plan_mapping.empty?

        # Build CASE statement from environment-specific plan_ids
        # This maps each plan_id in the array to its corresponding plan_name_uid
        case_statement = plan_mapping.map do |plan_id, plan_name_uid|
          "WHEN #{plan_id} THEN #{plan_name_uid}"
        end.join("\n                  ")

        each_sub_batch do |sub_batch|
          connection.execute(
            <<~SQL
              UPDATE ci_runners
              SET allowed_plan_name_uids = (
                SELECT COALESCE(array_agg(
                  CASE plan_id
                    #{case_statement}
                  END
                  ORDER BY plan_id_index
                ), '{}'::smallint[])
                FROM unnest(ci_runners.allowed_plan_ids) WITH ORDINALITY AS t(plan_id, plan_id_index)
              )
              WHERE ci_runners.id IN (#{sub_batch.select(:id).to_sql})
                AND ci_runners.allowed_plan_name_uids = '{}'
            SQL
          )
        end
      end
    end
  end
end
