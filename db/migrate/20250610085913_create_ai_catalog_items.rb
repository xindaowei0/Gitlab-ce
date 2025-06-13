# frozen_string_literal: true

class CreateAiCatalogItems < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :ai_catalog_items do |t|
      # workflow, agent, tool, etc
      t.integer :type_id, limit: 2, index: true, null: false
      # this can be null for instance level, or a group or a project or a user namespace?
      t.references :namespace, index: true, foreign_key: { on_delete: :cascade }
      t.text :name, null: false, limit: 255
      t.text :description, null: false, limit: 255
      t.boolean :system, null: false, default: false

      t.timestamps null: false
    end
  end
end
