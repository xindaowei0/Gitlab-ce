# frozen_string_literal: true

class AddRootRedirectToApplicationSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  TABLE_NAME = :application_settings
  COLUMN_NAME = :root_redirect

  def change
    add_column TABLE_NAME, COLUMN_NAME, :boolean, default: false, null: false
  end
end
