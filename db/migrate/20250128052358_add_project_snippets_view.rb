# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddProjectSnippetsView < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    reversible do |direction|
      direction.up do
        execute <<-SQL
          CREATE VIEW project_snippets_routes_view AS
            SELECT sr.snippet_id,
                   sh.name AS repository_storage,
                   sr.disk_path,
                   r.path AS path_with_namespace,
                   r.name AS name_with_namespace
            FROM snippets sn
            JOIN snippet_repositories sr
              ON (sn.id=sr.snippet_id AND sn.type='ProjectSnippet')
            JOIN shards sh
              ON (sr.shard_id = sh.id)
            JOIN routes r
              ON (r.source_id = sn.project_id AND source_type = 'Project');
        SQL
      end
      direction.down do
        execute <<-SQL
          DROP VIEW project_snippets_routes_view;
        SQL
      end
    end
  end
end
