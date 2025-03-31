# frozen_string_literal: true

class AddLifecycleFkToWorkItemCustomLifecycleStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :work_item_custom_lifecycle_statuses, :work_item_custom_lifecycles,
      column: :work_item_custom_lifecycle_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :work_item_custom_lifecycle_statuses, column: :work_item_custom_lifecycle_id
    end
  end
end
