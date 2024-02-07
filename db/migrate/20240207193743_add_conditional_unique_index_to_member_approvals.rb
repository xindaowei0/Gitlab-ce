# frozen_string_literal: true

class AddConditionalUniqueIndexToMemberApprovals < Gitlab::Database::Migration[2.2]
  milestone '16.9'

  disable_ddl_transaction!

  INDEX_NAME = 'index_member_approvals_on_unique_pending'

  # Adds a partial unique index that only applies to rows where status is 'pending'
  # This enforces that there can only be one 'pending' request for the same
  # member_id, member_namespace_id, and new_access_level combination
  def up
    add_concurrent_index :member_approvals, [:member_id, :member_namespace_id, :new_access_level],
      unique: true, where: "status = 0", name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :member_approvals, INDEX_NAME
  end
end
