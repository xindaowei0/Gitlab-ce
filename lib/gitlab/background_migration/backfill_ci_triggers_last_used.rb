# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillCiTriggersLastUsed < Gitlab::BackgroundMigration::BatchedMigrationJob
      operation_name :backfill_ci_triggers_last_used
      feature_category :continuous_integration

      def perform
        each_sub_batch do |sub_batch|
          sub_batch
            .update_all(<<~SQL)
              last_used = (
                SELECT created_at
                FROM p_ci_pipelines
                WHERE p_ci_pipelines.trigger_id = ci_triggers.id
                ORDER BY trigger_id, id DESC
                LIMIT 1
              )
            SQL
        end
      end
    end
  end
end
