# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class RecalculateShardingKeyIdForOrphanedProjectRunners < BatchedMigrationJob
      operation_name :recalculate_sharding_key_id_on_project_runners
      scope_to ->(relation) { relation.where(runner_type: 3).where.not(sharding_key_id: nil) }
      feature_category :runner

      class CiRunner < ::Ci::ApplicationRecord
        self.table_name = :ci_runners
        self.primary_key = :id
      end

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.where_not_exists(
            # With a missing project connection
            CiRunnerProject
              .where("#{CiRunner.table_name}.id = #{CiRunnerProject.table_name}.runner_id")
              .where("#{CiRunner.table_name}.sharding_key_id = #{CiRunnerProject.table_name}.project_id")
              .limit(1)
          ).where_exists(
            # But with a fallback project connection
            CiRunnerProject.where("#{CiRunner.table_name}.id = #{CiRunnerProject.table_name}.runner_id").limit(1)
          ).update_all <<~SQL
            sharding_key_id = (
              #{CiRunnerProject
                .where("#{CiRunner.table_name}.id = #{CiRunnerProject.table_name}.runner_id")
                .order(id: :asc)
                .limit(1)
                .select(:project_id).to_sql}
              )
          SQL
        end
      end
    end
  end
end
