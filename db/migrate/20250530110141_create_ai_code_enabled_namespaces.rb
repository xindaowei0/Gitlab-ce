# frozen_string_literal: true

class CreateAiCodeEnabledNamespaces < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :ai_code_enabled_namespaces do |t|
      t.references :namespace, null: false, index: true
      t.references :connection, null: false, index: true
      t.jsonb :metadata, null: false, default: {}
      t.integer :state, null: false, default: 0, limit: 2

      t.timestamps_with_timezone
    end

    add_index :ai_code_enabled_namespaces, [:namespace_id, :connection_id],
      unique: true,
      name: 'idx_unique_ai_code_enabled_namespace_connection'
  end
end
