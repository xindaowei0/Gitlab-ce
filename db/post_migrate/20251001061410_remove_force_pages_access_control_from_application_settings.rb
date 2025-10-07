# frozen_string_literal: true

class RemoveForcePagesAccessControlFromApplicationSettings < Gitlab::Database::Migration[2.3]
  milestone '18.5'

  def up
    remove_column :application_settings, :force_pages_access_control
  end

  def down
    add_column :application_settings, :force_pages_access_control, :boolean, default: false, null: false
  end
end
