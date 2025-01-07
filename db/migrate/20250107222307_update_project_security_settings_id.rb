# frozen_string_literal: true

class UpdateProjectSecuritySettingsId < Gitlab::Database::Migration[2.2]
  milestone '17.8'
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  TABLE_NAME = :project_security_settings

  def up
    execute <<~SQL
      UPDATE project_security_settings
      SET id = project_id
      WHERE id IS NULL
    SQL

    execute <<~SQL
      ALTER TABLE #{TABLE_NAME}
      DROP CONSTRAINT IF EXISTS project_security_settings_pkey
    SQL

    execute <<~SQL
      ALTER TABLE #{TABLE_NAME}
      ADD CONSTRAINT project_security_settings_pkey PRIMARY KEY (id)
    SQL
  end

  def down
    execute <<~SQL
      ALTER TABLE #{TABLE_NAME}
      DROP CONSTRAINT IF EXISTS project_security_settings_pkey
    SQL

    execute <<~SQL
      ALTER TABLE #{TABLE_NAME}
      ADD CONSTRAINT project_security_settings_pkey PRIMARY KEY (project_id)
    SQL
  end
end
