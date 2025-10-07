# frozen_string_literal: true

class MigrateForcePagesAccessControlData < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell_setting
  milestone '18.5'

  def up
    execute <<-SQL
      UPDATE application_settings
      SET pages_access_control = CASE
        WHEN force_pages_access_control = true THEN 2
        ELSE 0
      END
    SQL
  end

  def down
    execute <<-SQL
      UPDATE application_settings
      SET force_pages_access_control = (pages_access_control > 0)
    SQL
  end
end
