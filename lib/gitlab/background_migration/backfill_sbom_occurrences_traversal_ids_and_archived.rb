# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillSbomOccurrencesTraversalIdsAndArchived < BatchedMigrationJob
      feature_category :dependency_management
      operation_name :backfill_sbom_occurrences_traversal_ids_and_archived

      def perform
        project_ids_map = connection.execute(fetch_project_ids).to_a

        connection.transaction do
          each_sub_batch do |relation|
            batch_start_id, batch_end_id = relation.pick(Arel.sql("MIN(#{batch_column}), MAX(#{batch_column})"))
            project_ids_map.each do |row|
              connection.exec_query(
                create_update_sql(batch_start_id, batch_end_id, row["id"], row["traversal_ids"], row["archived"])
              )
            end
          end
        end
      end

      private

      def fetch_project_ids
        <<~SQL
          SELECT
            projects.id, namespaces.traversal_ids, projects.archived
          FROM
            projects JOIN namespaces ON namespaces.id = projects.namespace_id
        SQL
      end

      def create_update_sql(batch_start_id, batch_end_id, project_id, traversal_ids, archived)
        <<~SQL
          UPDATE
            sbom_occurrences
          SET
            traversal_ids = '#{traversal_ids}',
            archived = #{archived}
          WHERE
            sbom_occurrences.project_id = #{project_id} AND
            sbom_occurrences.id >= #{batch_start_id} AND
            sbom_occurrences.id <= #{batch_end_id};
        SQL
      end
    end
  end
end
