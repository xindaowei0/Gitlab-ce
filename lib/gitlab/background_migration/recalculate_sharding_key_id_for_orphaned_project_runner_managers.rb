# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class RecalculateShardingKeyIdForOrphanedProjectRunnerManagers < BatchedMigrationJob
      operation_name :recalculate_sharding_key_id_on_project_runner_managers
      scope_to ->(relation) { relation.where(runner_type: 3).where.not(sharding_key_id: nil) }
      feature_category :runner

      class CiRunnerMachine < ::Ci::ApplicationRecord
        self.table_name = :ci_runner_machines
        self.primary_key = :id
      end

      class CiRunnerProject < ::Ci::ApplicationRecord
        self.table_name = :ci_runner_projects
        self.primary_key = :id
      end

      def perform
        distinct_each_batch do |sub_batch|
          runner_projects =
            CiRunnerProject.where("#{CiRunnerProject.table_name}.runner_id = #{CiRunnerMachine.table_name}.runner_id")
          runner_managers_missing_owner_project =
            CiRunnerMachine.where(runner_id: sub_batch.pluck(:runner_id))
              .where_not_exists( # With a missing project connection
                runner_projects
                  .where("#{CiRunnerProject.table_name}.project_id = #{CiRunnerMachine.table_name}.sharding_key_id")
                  .limit(1)
              )
          # But with a fallback project connection
          runner_managers_with_fallback_owner =
            runner_managers_missing_owner_project.where_exists(runner_projects.limit(1))

          runner_managers_with_fallback_owner.update_all <<~SQL
            sharding_key_id = (#{runner_projects.order(id: :asc).limit(1).select(:project_id).to_sql})
          SQL

          # NOTE: We don't need to delete orphaned runner managers given that the runners will cascade the deletion
        end
      end
    end
  end
end
