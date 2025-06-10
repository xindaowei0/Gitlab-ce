# frozen_string_literal: true

class CreateAiCatalogItems < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  skip_require_disable_ddl_transactions!

  def change
    create_table :ai_catalog_items do |t|
      # workflow, agent, mcp, etc
      t.integer :type_id, limit: 2, index: true, null: false
      # this can be null for instance level, or a group or a project or a user namespace?
      t.references :namespace, index: true, foreign_key: { on_delete: :cascade }
      t.text :name, null: false, limit: 255
      t.text :description, null: false, limit: 255
      t.boolean :system, null: false, default: false

      t.timestamps null: false
    end

    create_table :ai_catalog_agents, id: false do |t|
      t.references :item, foreign_key: { to_table: :ai_catalog_items, on_delete: :cascade }, null: false
      # we need this here for sharding
      t.references :namespace, index: true, foreign_key: { on_delete: :cascade }


      # all agent specific columns go here
      t.text :url, limit: 255
    end


    create_table :ai_catalog_workflows, id: false do |t|
      t.references :item, foreign_key: { to_table: :ai_catalog_items, on_delete: :cascade }, null: false
      # we need this here for sharding
      t.references :namespace, index: true, foreign_key: { on_delete: :cascade }

      # all workflow specific columns go here
      t.text :model, limit: 255
    end

    create_table :ai_catalog_mcps, id: false do |t|
      t.references :item, foreign_key: { to_table: :ai_catalog_items, on_delete: :cascade }, null: false
      # we need this here for sharding
      t.references :namespace, index: true, foreign_key: { on_delete: :cascade }

      # all mcp specific columns go here
      t.text :something, limit: 255
    end

    up_only do
      execute "ALTER TABLE ai_catalog_agents ADD PRIMARY KEY (item_id);"
      execute "ALTER TABLE ai_catalog_workflows ADD PRIMARY KEY (item_id);"
      execute "ALTER TABLE ai_catalog_mcps ADD PRIMARY KEY (item_id);"
    end
  end
end
