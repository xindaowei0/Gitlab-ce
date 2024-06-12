# frozen_string_literal: true

class AddWorkItemTypeDefinitions < Gitlab::Database::Migration[2.2]
  milestone '17.1'
  enable_lock_retries!

  def change
    create_table :work_item_type_definitions do |t|
      t.bigint :namespace_id
      t.timestamps_with_timezone null: false
      t.integer :cached_markdown_version
      t.smallint :base_type, null: false, default: 0
      t.text :name, null: false, limit: 255
      t.text :description, limit: 255
      t.text :description_html, limit: 255
      t.text :icon_name, limit: 255

      t.index 'namespace_id, LOWER(name)', unique: true, name: 'work_item_type_definitions_namespace_id_and_name_unique'
      t.index [:base_type, :id], unique: true, name: 'idx_work_item_type_definitions_on_base_type_id'
    end
  end
end


