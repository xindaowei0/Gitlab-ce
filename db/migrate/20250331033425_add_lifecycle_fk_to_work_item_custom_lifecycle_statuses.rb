# frozen_string_literal: true

class AddLifecycleFkToWorkItemCustomLifecycleStatuses < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    add_concurrent_foreign_key :work_item_custom_lifecycle_statuses, :work_item_custom_lifecycles,
      column: :lifecycle_id, on_delete: :cascade
    add_concurrent_index :work_item_custom_lifecycle_statuses, :lifecycle_id,
      name: 'idx_wi_custom_lifecycle_statuses_on_lifecycle_id'
  end

  def down
    remove_foreign_key_if_exists :work_item_custom_lifecycle_statuses, column: :lifecycle_id
    remove_concurrent_index_by_name :work_item_custom_lifecycle_statuses,
      'idx_wi_custom_lifecycle_statuses_on_lifecycle_id'
  end
end
