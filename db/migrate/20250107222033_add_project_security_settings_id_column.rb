# frozen_string_literal: true

class AddProjectSecuritySettingsIdColumn < Gitlab::Database::Migration[2.2]
  milestone '17.8'
  disable_ddl_transaction!

  TABLE_NAME = :project_security_settings

  def up
    add_column TABLE_NAME, :id, :bigserial
  end

  def down
    remove_column TABLE_NAME, :id
  end
end
