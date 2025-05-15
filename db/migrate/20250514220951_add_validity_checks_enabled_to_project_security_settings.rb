# frozen_string_literal: true

class AddValidityChecksEnabledToProjectSecuritySettings < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  TABLE_NAME = :project_security_settings
  COLUMN_NAME = :validity_checks_enabled

  def up
    add_column TABLE_NAME, COLUMN_NAME, :boolean, null: false,
      default: false
  end

  def down
    remove_column TABLE_NAME, COLUMN_NAME
  end
end
