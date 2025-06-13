# frozen_string_literal: true

class CreateAiCatalogTools < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :ai_catalog_tools, id: false do |t|
      t.references :item, foreign_key: { to_table: :ai_catalog_items, on_delete: :cascade }, null: false
      # we need this here for sharding
      t.references :namespace, index: true, foreign_key: { on_delete: :cascade }

      # all tool specific columns go here
      t.text :something, limit: 255
    end

    up_only do
      execute "ALTER TABLE ai_catalog_tools ADD PRIMARY KEY (item_id);"
    end
  end
end
