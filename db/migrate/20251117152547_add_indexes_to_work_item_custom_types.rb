# frozen_string_literal: true

class AddIndexesToWorkItemCustomTypes < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.6'

  def up
    add_concurrent_index :work_item_custom_types, :organization_id
    add_concurrent_index :work_item_custom_types, :namespace_id
    add_concurrent_index :work_item_custom_types, [:organization_id, :name],
      unique: true,
      where: 'organization_id IS NOT NULL',
      name: 'index_work_item_custom_types_on_org_id_and_name'
    add_concurrent_index :work_item_custom_types, [:namespace_id, :name],
      unique: true,
      where: 'namespace_id IS NOT NULL',
      name: 'index_work_item_custom_types_on_namespace_id_and_name'
  end

  def down
    remove_concurrent_index_by_name :work_item_custom_types, 'index_work_item_custom_types_on_namespace_id_and_name'
    remove_concurrent_index_by_name :work_item_custom_types, 'index_work_item_custom_types_on_org_id_and_name'
    remove_concurrent_index_by_name :work_item_custom_types, :namespace_id
    remove_concurrent_index_by_name :work_item_custom_types, :organization_id
  end
end
