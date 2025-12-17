# frozen_string_literal: true

class CreateAiNamespaceAccessEntityRules < Gitlab::Database::Migration[2.3]
  milestone '18.8'

  def change
    create_table :ai_namespace_accessible_entity_rules do |t|
      t.bigint :root_namespace_id, null: false, index: false
      t.references :through_namespace,
        null: false,
        index: false,
        foreign_key: { to_table: :namespaces, on_delete: :cascade }

      t.text :accessible_entity, null: false, limit: 255

      t.timestamps_with_timezone null: false

      t.index [:through_namespace_id, :accessible_entity],
        unique: true,
        name: 'index_ai_naer_on_through_namespace_on_accessible_entity'

      t.index [:root_namespace_id, :accessible_entity],
        unique: false,
        name: 'index_ai_naer_on_root_namespace_on_accessible_entity'
    end
  end
end
