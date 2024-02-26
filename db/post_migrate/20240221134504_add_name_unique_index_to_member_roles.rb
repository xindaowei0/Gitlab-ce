# frozen_string_literal: true

class AddNameUniqueIndexToMemberRoles < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '16.10'

  OLD_INDEX_NAME = 'index_member_roles_on_namespace_id'
  INDEX_NAME = 'index_member_roles_on_namespace_id_name_unique'

  def up
    remove_concurrent_index_by_name :member_roles, OLD_INDEX_NAME

    add_concurrent_index :member_roles, [:namespace_id, :name], name: INDEX_NAME, unique: true
  end

  def down
    remove_concurrent_index_by_name :member_roles, INDEX_NAME

    add_concurrent_index :member_roles, [:namespace_id], name: OLD_INDEX_NAME
  end
end
