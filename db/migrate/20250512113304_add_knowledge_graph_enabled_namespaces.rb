# frozen_string_literal: true

class AddKnowledgeGraphEnabledNamespaces < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  UNIQUE_NAMESPACE_ID_INDEX_NAME = 'unique_knowledge_graph_enabled_namespaces_on_namespace_id'
  STATE_INDEX_NAME = 'index_knowledge_graph_enabled_namespaces_on_state'
  CONSTRAINT_NAME = 'c_knowledge_graph_namespaces_on_namespace_id_and_namespace_identifier'
  CONSTRAINT_QUERY = <<~SQL
    namespace_id IS NULL OR namespace_identifier = namespace_id
  SQL

  def change
    create_table :knowledge_graph_enabled_namespaces do |t|
      t.bigint :namespace_id, null: true
      t.bigint :namespace_identifier, null: false
      t.timestamps_with_timezone null: false
      t.integer :state, null: false, default: 0, limit: 2

      t.index :namespace_id, unique: true, name: UNIQUE_NAMESPACE_ID_INDEX_NAME, using: :btree
      t.index :state, name: STATE_INDEX_NAME, using: :btree
      t.check_constraint CONSTRAINT_QUERY, name: CONSTRAINT_NAME
    end
  end
end
