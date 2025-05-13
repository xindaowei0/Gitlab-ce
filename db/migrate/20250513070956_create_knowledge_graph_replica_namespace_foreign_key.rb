# frozen_string_literal: true

class CreateKnowledgeGraphReplicaNamespaceForeignKey < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    add_concurrent_foreign_key :knowledge_graph_replicas, :knowledge_graph_enabled_namespaces,
      column: :knowledge_graph_enabled_namespace_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :knowledge_graph_replicas, column: :knowledge_graph_enabled_namespace_id
    end
  end
end
