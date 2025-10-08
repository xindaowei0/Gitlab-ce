# frozen_string_literal: true

class AddIdentifierColumnOnItem < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.5'
  INDEX_NAME = 'index_ai_catalog_items_on_organization_id_identifier_item_type'

  def up
    add_column :ai_catalog_items, :identifier, :text, if_not_exists: true
    add_concurrent_index :ai_catalog_items, [:organization_id, :identifier, :item_type], name: INDEX_NAME
    add_text_limit :ai_catalog_items, :identifier, 255
  end

  def down
    remove_concurrent_index_by_name :ai_catalog_items, INDEX_NAME
    remove_column :ai_catalog_items, :identifier, :text
  end
end
