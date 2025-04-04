# frozen_string_literal: true

class AddStatusFkToWorkItemCustomLifecycleStatuses < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    add_concurrent_foreign_key :work_item_custom_lifecycle_statuses, :work_item_custom_statuses,
      column: :status_id, on_delete: :cascade
    add_concurrent_index :work_item_custom_lifecycle_statuses, :status_id,
      name: 'idx_wi_custom_lifecycle_statuses_on_status_id'
  end

  def down
    remove_foreign_key_if_exists :work_item_custom_lifecycle_statuses, column: :status_id
    remove_concurrent_index_by_name :work_item_custom_lifecycle_statuses,
      'idx_wi_custom_lifecycle_statuses_on_status_id'
  end
end
