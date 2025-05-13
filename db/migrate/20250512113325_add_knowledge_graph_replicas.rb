# frozen_string_literal: true

class AddKnowledgeGraphReplicas < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  NAMESPACE_ID_INDEX_NAME = 'index_knowledge_graph_replicas_on_namespace_id'
  STATE_INDEX_NAME = 'index_knowledge_graph_replicas_on_state'
  ENABLED_NAMESPACE_ID_AND_NODE_ID_INDEX_NAME = 'u_knowledge_graph_replica_namespace_id_and_zoekt_node_id'

  def change
    create_table :knowledge_graph_replicas do |t|
      t.bigint :knowledge_graph_enabled_namespace_id, null: true
      t.bigint :zoekt_node_id, null: false
      t.timestamps_with_timezone null: false
      t.integer :state, null: false, default: 0, limit: 2

      t.index :knowledge_graph_enabled_namespace_id, name: NAMESPACE_ID_INDEX_NAME, using: :btree
      t.index :state, name: STATE_INDEX_NAME, using: :btree
      t.index [:knowledge_graph_enabled_namespace_id, :zoekt_node_id],
        name: ENABLED_NAMESPACE_ID_AND_NODE_ID_INDEX_NAME, unique: true, using: :btree
    end
  end
end
