# frozen_string_literal: true

class CreateUserGroupMemberRolesTable < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :user_group_member_roles do |t|
      t.bigint :user_id, index: false
      t.bigint :group_id, null: false, index: false
      t.bigint :shared_with_group_id, index: false
      t.bigint :member_role_id, index: false
      t.timestamps_with_timezone null: false
    end
  end
end
