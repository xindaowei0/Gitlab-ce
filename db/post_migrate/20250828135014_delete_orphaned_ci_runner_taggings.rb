# frozen_string_literal: true

class DeleteOrphanedCiRunnerTaggings < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  milestone '18.4'

  def up
    connection.execute(
      <<~SQL
        DELETE FROM ci_runner_taggings
        WHERE NOT EXISTS (
            SELECT 1 AS one
            FROM tags
            WHERE id = ci_runner_taggings.tag_id);
      SQL
    )
  end

  # no-op
  def down; end
end
