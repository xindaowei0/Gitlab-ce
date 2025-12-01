# frozen_string_literal: true

class AddForeignKeysToWorkItemCustomTypes < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.6'

  def up
    add_concurrent_foreign_key :work_item_custom_types, :organizations,
      column: :organization_id,
      on_delete: :cascade

    add_concurrent_foreign_key :work_item_custom_types, :namespaces,
      column: :namespace_id,
      on_delete: :cascade
  end

  def down
    remove_foreign_key_if_exists :work_item_custom_types, column: :organization_id
    remove_foreign_key_if_exists :work_item_custom_types, column: :namespace_id
  end
end
