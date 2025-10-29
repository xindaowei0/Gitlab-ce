# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillMissingNamespaceDetails < BatchedMigrationJob
      operation_name :backfill_missing_namespace_details
      feature_category :groups_and_projects

      def perform
        each_sub_batch do |sub_batch|
          upsert_namespace_details(sub_batch)
        end
      end

      private

      def upsert_namespace_details(relation)
        connection.execute(<<~SQL)
          INSERT INTO namespace_details (description, description_html, cached_markdown_version, created_at, updated_at, namespace_id)
          SELECT namespaces.description, namespaces.description_html, namespaces.cached_markdown_version, NOW(), NOW(), namespaces.id
          FROM namespaces
          INNER JOIN (#{relation.select(:id).to_sql}) AS batch ON namespaces.id = batch.id
          LEFT JOIN namespace_details ON namespace_details.namespace_id = namespaces.id
          WHERE namespace_details.namespace_id IS NULL
        SQL
      end
    end
  end
end
