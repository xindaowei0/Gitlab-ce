# frozen_string_literal: true

class AddIndexToWorkItemCurrentStatusesOnCustomStatusId < Gitlab::Database::Migration[2.2]
  milestone '18.0'
  disable_ddl_transaction!

  def up
    add_concurrent_index :work_item_current_statuses, :custom_status_id,
      name: 'idx_work_item_current_statuses_on_custom_status_id'
  end

  def down
    remove_concurrent_index_by_name :work_item_current_statuses, 'idx_work_item_current_statuses_on_custom_status_id'
  end
end
