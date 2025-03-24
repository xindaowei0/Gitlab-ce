# frozen_string_literal: true

class AddDesignManagementActionUploadsShardingKeysNotNullCheck < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_not_null_constraint :design_management_action_uploads, :namespace_id
  end

  def down
    remove_not_null_constraint :design_management_action_uploads, :namespace_id
  end
end
