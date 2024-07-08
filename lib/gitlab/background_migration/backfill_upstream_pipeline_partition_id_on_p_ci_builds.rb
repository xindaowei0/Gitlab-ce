# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillUpstreamPipelinePartitionIdOnPCiBuilds < BatchedMigrationJob
      operation_name :update_all
      scope_to ->(relation) { relation.where.not(upstream_pipeline_id: nil) }
      feature_category :continuous_integration

      def perform
        each_sub_batch do |sub_batch|
          sub_batch
            .where('p_ci_builds.upstream_pipeline_id = ci_pipelines.id')
            .update_all('upstream_pipeline_partition_id = ci_pipelines.partition_id FROM ci_pipelines')
        end
      end
    end
  end
end
