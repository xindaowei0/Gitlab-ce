# frozen_string_literal: true

class CreateAdminRoles < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    create_table :admin_roles do |t|
      t.string :name, null: false
      t.text :description, limit: 255
      t.text :permissions, null: false

      t.timestamps_with_timezone null: false
    end

    add_index :admin_roles, :name, unique: true
    add_index :admin_roles, :permissions
  end
end
