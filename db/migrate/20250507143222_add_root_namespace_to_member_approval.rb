# frozen_string_literal: true

class AddRootNamespaceToMemberApproval < Gitlab::Database::Migration[2.3]
  milestone '18.0'
  disable_ddl_transaction!

  def up
    add_column :member_approvals, :root_namespace_id, :bigint

    add_concurrent_index :member_approvals, :root_namespace_id,
      where: "status = 0", name: :index_member_approvals_on_root_namespace_id_and_status
  end

  def down
    remove_concurrent_index_by_name :member_approvals, :index_member_approvals_on_root_namespace_id_and_status
    remove_column :member_approvals, :root_namespace_id
  end
end
