# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillPCiPipelineIids < BatchedMigrationJob
      operation_name :backfill_p_ci_pipeline_iids
      feature_category :continuous_integration

      # rubocop:disable Database/AvoidScopeTo -- Uses partition pruning
      scope_to ->(relation) { relation.where([@job_arguments].to_h) }
      # rubocop:enable Database/AvoidScopeTo

      def self.job_arguments_count
        2
      end

      def perform
        each_sub_batch do |sub_batch|
          connection.execute(<<~SQL)
            INSERT INTO p_ci_pipeline_iids (project_id, iid)
            #{sub_batch.select(:project_id, :iid).where.not(iid: nil).to_sql}
            ON CONFLICT DO NOTHING
          SQL
        end
      end
    end
  end
end
