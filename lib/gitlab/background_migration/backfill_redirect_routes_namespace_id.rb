# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillRedirectRoutesNamespaceId < BatchedMigrationJob
      operation_name :backfill_redirect_routes_namespace_id
      feature_category :groups_and_projects

      def perform
        update_namespace_redirect_routes
        update_project_redirect_routes
      end

      private

      def update_namespace_redirect_routes
        each_sub_batch do |sub_batch|
          batched_relation = sub_batch
            .joins('inner join namespaces on redirect_routes.source_id = namespaces.id')
            .where(source_type: 'Namespace', namespace_id: nil)
            .select(:id, 'namespaces.id as namespace_id')

          connection.execute(<<~SQL)
            WITH batched_relation AS (#{batched_relation.to_sql})
            UPDATE redirect_routes
            SET namespace_id = batched_relation.namespace_id
            FROM batched_relation
            WHERE redirect_routes.id = batched_relation.id
          SQL
        end
      end

      def update_project_redirect_routes
        each_sub_batch do |sub_batch|
          batched_relation = sub_batch.joins('inner join projects on redirect_routes.source_id = projects.id')
            .where(source_type: 'Project', namespace_id: nil)
            .select(:id, 'projects.project_namespace_id')

          connection.execute(<<~SQL)
            WITH batched_relation AS (#{batched_relation.to_sql})
            UPDATE redirect_routes
            SET namespace_id = batched_relation.project_namespace_id
            FROM batched_relation
            WHERE redirect_routes.id = batched_relation.id
          SQL
        end
      end
    end
  end
end
