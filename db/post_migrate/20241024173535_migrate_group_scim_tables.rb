# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class MigrateGroupScimTables < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  def up
    connection.execute <<~SQL
      INSERT INTO group_scim_identities (id, group_id, user_id, extern_uid, created_at, updated_at)
      SELECT
          id,
          group_id,
          user_id,
          extern_uid,
          created_at,
          updated_at
      FROM
          scim_identities
      WHERE
          group_id is NOT NULL

    SQL

    connection.execute <<~SQL
      INSERT INTO group_scim_auth_access_tokens (id, group_id, token_encrypted, created_at, updated_at)
      SELECT
          id,
          group_id,
          token_encrypted::bytea,
          created_at,
          updated_at
      FROM
          scim_oauth_access_tokens
      WHERE
          group_id is NOT NULL
    SQL
  end

  def down
    connection.execute <<~SQL
      DELETE FROM group_scim_identities
    SQL

    connection.execute <<~SQL
      DELETE FROM group_scim_auth_access_tokens
    SQL
  end
end
