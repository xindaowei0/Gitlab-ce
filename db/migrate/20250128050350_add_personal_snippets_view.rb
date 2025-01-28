# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddPersonalSnippetsView < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    reversible do |direction|
      direction.up do
        execute <<-SQL
          CREATE VIEW personal_snippets_view AS
            SELECT sr.snippet_id,
                   sh.name AS repository_storage,
                   sr.disk_path
            FROM snippets sn
            JOIN snippet_repositories sr
              ON (sn.id=sr.snippet_id AND sn.type='PersonalSnippet')
            JOIN shards sh
              ON (sr.shard_id = sh.id);
        SQL
      end
      direction.down do
        execute <<-SQL
          DROP VIEW personal_snippets_view;
        SQL
      end
    end
  end
end
