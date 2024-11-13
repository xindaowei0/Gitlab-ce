# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class DestroyRedundantProjectMemberships < BatchedMigrationJob
      operation_name :destroy_redundant_project_memberships
      feature_category :groups_and_projects
      job_arguments :root_groups

      def perform
        root_groups_join = if root_groups
          <<~SQL
            INNER JOIN namespaces ON projects.project_namespace_id = namespaces.id
                   AND namespaces.traversal_ids[1] = ANY(#{root_groups})
          SQL
        else
          ''
        end

        each_sub_batch do |sub_batch|
          sql = <<~SQL
            WITH projects AS (
              #{sub_batch.to_sql}
            )
            DELETE FROM ONLY members
            WHERE members.id IN (
            SELECT project_members.id
            FROM members AS project_members
            INNER JOIN projects ON projects.id = project_members.source_id AND project_members.source_type = 'Project'
            #{root_groups_join}
            WHERE NOT EXISTS (
                SELECT 1
                FROM project_authorizations
                WHERE project_authorizations.user_id = project_members.user_id
                  AND project_authorizations.project_id = project_members.source_id
                  AND project_authorizations.access_level = project_members.access_level
              )
            )

          SQL
          connection.execute(sql)
        end
      end
    end
  end
end
