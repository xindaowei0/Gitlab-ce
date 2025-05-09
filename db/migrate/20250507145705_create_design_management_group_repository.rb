# frozen_string_literal: true

class CreateDesignManagementGroupRepository < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.0'

  def change
    create_table :design_management_group_repositories do |t|
      t.bigint :group_id, null: false, index: true
      t.text :disk_path, limit: 255
      t.timestamps_with_timezone null: false
    end
  end
end
