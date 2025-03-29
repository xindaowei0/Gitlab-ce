# frozen_string_literal: true

class CreateAdminRoles < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  PERMISSION_INDEX_NAME = 'index_admin_roles_on_permissions'
  NAME_INDEX_NAME = 'index_admin_roles_on_name'

  def up
    create_table :admin_roles do |t|
      t.text :name, null: false, limit: 255
      t.text :description, limit: 255
      t.jsonb :permissions, null: false, default: {}

      t.timestamps_with_timezone null: false
    end

    add_index :admin_roles, :name, name: NAME_INDEX_NAME, unique: true
    add_concurrent_index :admin_roles, :permissions, name: PERMISSION_INDEX_NAME, using: :gin
  end

  def down
    remove_concurrent_index_by_name :admin_roles, PERMISSION_INDEX_NAME
    remove_concurrent_index_by_name :admin_roles, NAME_INDEX_NAME
    drop_table :admin_roles
  end
end
