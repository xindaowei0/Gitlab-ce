# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillShardingKeyIdOnCiRunners < BatchedMigrationJob
      operation_name :backfill_sharding_key_on_ci_runners
      scope_to ->(relation) { relation.where(runner_type: [2, 3]) }

      feature_category :runner

      def perform
        each_sub_batch do |sub_batch|
          connection.exec_update(update_group_runners_sql(sub_batch))
          connection.exec_update(update_project_runners_sql(sub_batch))
        end
      end

      private

      def update_group_runners_sql(sub_batch)
        <<~SQL
          UPDATE ci_runners
          SET sharding_key_id = ci_runner_namespaces.namespace_id
          FROM ci_runner_namespaces
          WHERE
            ci_runners.id IN (#{sub_batch.select(:id).to_sql})
              AND ci_runner_namespaces.runner_id = ci_runners.id;
        SQL
      end

      def update_project_runners_sql(sub_batch)
        <<~SQL
          UPDATE ci_runners
          SET sharding_key_id = (
            SELECT ci_runner_projects.project_id
            FROM ci_runner_projects
            WHERE ci_runner_projects.runner_id = ci_runners.id
            ORDER BY ci_runner_projects.id ASC
            LIMIT 1
          )
          FROM ci_runner_projects
          WHERE ci_runners.id IN (#{sub_batch.select(:id).to_sql})
            AND ci_runner_projects.runner_id = ci_runners.id;
        SQL
      end
    end
  end
end
