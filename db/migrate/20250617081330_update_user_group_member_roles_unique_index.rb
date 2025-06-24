# frozen_string_literal: true

class UpdateUserGroupMemberRolesUniqueIndex < Gitlab::Database::Migration[2.3]
  milestone '18.2'
  disable_ddl_transaction!

  OLD_INDEX_NAME = 'unique_user_group_member_roles_all_ids'
  OLD_INDEX_COLUMNS = %i[user_id group_id shared_with_group_id member_role_id]
  NEW_INDEX_NAME = 'unique_user_group_member_roles_ids'
  NEW_INDEX_COLUMNS = %i[user_id group_id shared_with_group_id]

  def up
    remove_concurrent_index_by_name :user_group_member_roles,
      name: OLD_INDEX_NAME, if_exists: true

    add_concurrent_index :user_group_member_roles, NEW_INDEX_COLUMNS,
      name: NEW_INDEX_NAME, unique: true, nulls_not_distinct: true
  end

  def down
    remove_concurrent_index_by_name :user_group_member_roles,
      name: NEW_INDEX_NAME, if_exists: true

    add_concurrent_index :user_group_member_roles, OLD_INDEX_COLUMNS,
      name: OLD_INDEX_NAME, unique: true
  end
end
