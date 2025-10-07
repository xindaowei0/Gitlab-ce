# frozen_string_literal: true

class AddPagesAccessControlToApplicationSettings < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  def change
    add_column :application_settings, :pages_access_control, :integer, limit: 2, default: 0, null: false
  end
end
