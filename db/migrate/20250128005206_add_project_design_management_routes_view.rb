# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddProjectDesignManagementRoutesView < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    reversible do |direction|
      direction.up do
        execute <<-SQL
          CREATE VIEW project_design_management_routes_view AS
            SELECT p.id,
                   p.repository_storage as repository_storage,
                   r.path as path_with_namespace,
                   r.name as name_with_namespace
            FROM design_management_repositories dr
            JOIN projects p
                ON(dr.project_id = p.id)
            JOIN routes r
                ON (p.id = r.source_id AND source_type = 'Project')
            ORDER BY p.id;
        SQL
      end
      direction.down do
        execute <<-SQL
          DROP VIEW project_design_management_routes_view;
        SQL
      end
    end
  end
end
