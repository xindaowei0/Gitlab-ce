# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillPackagesDependenciesProjectId < BatchedMigrationJob
      operation_name :update_all
      scope_to ->(relation) { relation.where(project_id: nil) }
      feature_category :package_registry

      def perform
        each_sub_batch do |sub_batch|
          joined = sub_batch
            .joins('
              INNER JOIN packages_dependency_links ON packages_dependency_links.dependency_id = packages_dependencies.id
            ')
            .select('packages_dependencies.id, packages_dependency_links.project_id')
            .distinct

          ApplicationRecord.connection.execute <<~SQL
            WITH joined_cte(packages_dependency_id, project_id) AS MATERIALIZED (
              #{joined.to_sql}
            )
            UPDATE packages_dependencies
            SET project_id = joined_cte.project_id
            FROM joined_cte
            WHERE id = joined_cte.packages_dependency_id
          SQL
        end
      end
    end
  end
end
