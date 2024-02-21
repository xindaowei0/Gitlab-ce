# frozen_string_literal: true

class AddResourceFkToCatalogResourceComponentUsages < Gitlab::Database::Migration[2.2]
  milestone '16.10'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :catalog_resource_component_usages, :catalog_resources,
      column: :catalog_resource_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :catalog_resource_component_usages, column: :catalog_resource_id
    end
  end
end
