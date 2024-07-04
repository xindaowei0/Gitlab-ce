# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    # This background migration groups LFS object projects by lfs_project_id, project_id and repository_type.
    # It deduplicates LFS object projects and keeps the latest record while deleting the rest.
    class DeduplicateLfsObjectsProjects < BatchedMigrationJob
      operation_name :deduplicates_lfs_objects_projects
      feature_category :source_code_management

      # Temporary class to link AR model to the `lfs_objects_projects` table
      class LfsObjectsProject < ::ApplicationRecord
        include EachBatch

        self.table_name = 'lfs_objects_projects'
      end

      def perform
        distinct_each_batch do |relation|
          subquery = LfsObjectsProject
             .where(project_id: relation.pluck(:project_id))
             .select('lfs_object_id, project_id, repository_type, MAX(id) AS max_id')
             .group('lfs_object_id, project_id, repository_type')
             .having('COUNT(*) > 1')

          join_query = <<~SQL.squish
            INNER JOIN (#{subquery.to_sql}) AS duplicates
            ON lfs_objects_projects.project_id = duplicates.project_id
            AND lfs_objects_projects.lfs_object_id = duplicates.lfs_object_id
            AND lfs_objects_projects.repository_type = duplicates.repository_type
          SQL

          duplicated_lfs_objects_projects = LfsObjectsProject.joins(join_query).where.not(
            'lfs_objects_projects.id = duplicates.max_id'
          )

          duplicated_lfs_objects_projects.delete_all
        end
      end
    end
  end
end
