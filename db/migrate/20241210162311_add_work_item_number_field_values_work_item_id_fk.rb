# frozen_string_literal: true

class AddWorkItemNumberFieldValuesWorkItemIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :work_item_number_field_values, :issues,
      column: :work_item_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :work_item_number_field_values, column: :work_item_id
    end
  end
end
