# frozen_string_literal: true

class CreateUserAdminRoles < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    create_table :user_admin_roles do |t|
      t.bigint :user_id, null: false
      t.bigint :admin_role_id, null: false

      t.timestamps_with_timezone null: false
    end

    add_concurrent_index :user_admin_roles, [:user_id, :admin_role_id], unique: true
    add_concurrent_index :user_admin_roles, :user_id, unique: true
    add_concurrent_index :user_admin_roles, :admin_role_id
  end

  def down
    drop_table :user_admin_roles
  end
end
