# frozen_string_literal: true

class CreateAiCatalogItemsMcpServers < Gitlab::Database::Migration[2.3]
  milestone '18.9'

  def change
    create_table :ai_catalog_items_mcp_servers do |t|
      t.references :organization,
        foreign_key: { on_delete: :cascade },
        index: { name: 'idx_ai_catalog_items_mcp_servers_on_organization_id' },
        null: false

      t.bigint :ai_catalog_mcp_server_id, null: false
      t.bigint :ai_catalog_item_id, null: false, index: { name: 'index_ai_catalog_items_mcp_servers_on_item_id' }

      t.index [:ai_catalog_mcp_server_id, :ai_catalog_item_id],
        unique: true,
        name: 'index_ai_catalog_items_mcp_servers_on_server_and_item'
    end
  end
end
