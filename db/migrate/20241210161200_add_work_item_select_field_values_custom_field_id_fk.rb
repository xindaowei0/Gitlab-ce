# frozen_string_literal: true

class AddWorkItemSelectFieldValuesCustomFieldIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :work_item_select_field_values, :custom_fields,
      column: :custom_field_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :work_item_select_field_values, column: :custom_field_id
    end
  end
end
