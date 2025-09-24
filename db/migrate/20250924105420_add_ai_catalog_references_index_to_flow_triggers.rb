# frozen_string_literal: true

class AddAiCatalogReferencesIndexToFlowTriggers < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.5'

  INDEX_ON_CATALOG_ITEM_ID_NAME = 'index_ai_flow_triggers_on_ai_catalog_item_id'
  INDEX_ON_CATALOG_ITEM_VERSION_ID_NAME = 'index_ai_flow_triggers_on_ai_catalog_item_version_id'

  def up
    add_concurrent_index :ai_flow_triggers, :ai_catalog_item_id, name: INDEX_ON_CATALOG_ITEM_ID_NAME
    add_concurrent_index :ai_flow_triggers, :ai_catalog_item_version_id, name: INDEX_ON_CATALOG_ITEM_VERSION_ID_NAME
  end

  def down
    remove_concurrent_index_by_name :ai_flow_triggers, INDEX_ON_CATALOG_ITEM_ID_NAME
    remove_concurrent_index_by_name :ai_flow_triggers, INDEX_ON_CATALOG_ITEM_VERSION_ID_NAME
  end
end
