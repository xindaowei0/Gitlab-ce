# frozen_string_literal: true

class AddForeignKeyFromWorkItemCurrentStatusesToCustomStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  INDEX_NAME = 'idx_work_item_current_statuses_on_custom_status_id'

  def up
    add_concurrent_index :work_item_current_statuses, :custom_status_id,
      name: INDEX_NAME

    add_concurrent_foreign_key :work_item_current_statuses, :work_item_custom_statuses,
      column: :custom_status_id,
      on_delete: :nullify
  end

  def down
    with_lock_retries do
      remove_foreign_key :work_item_current_statuses, column: :custom_status_id
    end

    remove_concurrent_index_by_name :work_item_current_statuses, INDEX_NAME
  end
end
