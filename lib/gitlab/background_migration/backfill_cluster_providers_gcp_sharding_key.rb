# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillClusterProvidersGcpShardingKey < BatchedMigrationJob
      operation_name :backfill_cluster_providers_gcp_sharding_key
      feature_category :deployment_management

      def perform
        each_sub_batch do |sub_batch|
          start_id = sub_batch.minimum(:id)
          end_id = sub_batch.maximum(:id)

          connection.execute(<<~SQL)
            UPDATE cluster_providers_gcp
            SET
              organization_id = clusters.organization_id,
              namespace_id = clusters.group_id,
              project_id = clusters.project_id
            FROM clusters
            WHERE cluster_providers_gcp.cluster_id = clusters.id
                  AND cluster_providers_gcp.id BETWEEN #{start_id} AND #{end_id}
                  AND num_nonnulls(
                    cluster_providers_gcp.organization_id,
                    cluster_providers_gcp.namespace_id,
                    cluster_providers_gcp.project_id
                  ) != 1;
          SQL
        end
      end
    end
  end
end
