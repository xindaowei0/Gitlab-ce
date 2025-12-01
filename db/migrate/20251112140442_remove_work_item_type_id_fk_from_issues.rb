# frozen_string_literal: true

class RemoveWorkItemTypeIdFkFromIssues < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.6'

  def up
    remove_foreign_key :issues, :work_item_types, column: :work_item_type_id, if_exists: true
  end

  def down
    add_concurrent_foreign_key :issues, :work_item_types, column: :work_item_type_id, on_delete: :cascade
  end
end
