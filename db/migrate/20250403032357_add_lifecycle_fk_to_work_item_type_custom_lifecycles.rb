# frozen_string_literal: true

class AddLifecycleFkToWorkItemTypeCustomLifecycles < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    add_concurrent_foreign_key :work_item_type_custom_lifecycles, :work_item_custom_lifecycles,
      column: :lifecycle_id, on_delete: :cascade
    add_concurrent_index :work_item_type_custom_lifecycles, :lifecycle_id,
      name: 'idx_wi_type_custom_lifecycles_on_custom_lifecycle_id'
  end

  def down
    remove_concurrent_index_by_name :work_item_type_custom_lifecycles,
      'idx_wi_type_custom_lifecycles_on_custom_lifecycle_id'
    remove_foreign_key_if_exists :work_item_type_custom_lifecycles, column: :lifecycle_id
  end
end
