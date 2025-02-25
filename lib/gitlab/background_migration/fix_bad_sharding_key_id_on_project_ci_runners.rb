# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class FixBadShardingKeyIdOnProjectCiRunners < BatchedMigrationJob
      operation_name :fill_bad_sharding_key_id_on_project_ci_runners
      scope_to ->(relation) { relation.where(runner_type: 3) }

      feature_category :runner

      class CiRunner < ::Ci::ApplicationRecord
        self.table_name = 'ci_runners'
      end

      class CiRunnerProject < ::Ci::ApplicationRecord
        self.table_name = 'ci_runner_projects'
      end

      def perform
        sharding_key_update_expr = CiRunnerProject
          .where("#{CiRunnerProject.table_name}.runner_id = #{CiRunner.table_name}.id")
          .select(:project_id)
          .order(id: :asc)
          .limit(1)

        each_sub_batch do |sub_batch|
          sub_batch
            .where.not(sharding_key_id: nil)
            .where('NOT EXISTS (?)',
              CiRunnerProject
                .where("#{CiRunnerProject.table_name}.project_id = #{CiRunner.table_name}.sharding_key_id")
                .where("#{CiRunnerProject.table_name}.runner_id = #{CiRunner.table_name}.id")
                .select(1)
            )
            .limit(sub_batch_size)
            .update_all("sharding_key_id = (#{sharding_key_update_expr.to_sql})")
        end
      end
    end
  end
end
