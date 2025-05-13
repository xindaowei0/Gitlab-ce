# frozen_string_literal: true

class CreateKnowledgeGraphNamespaceForeignKey < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    add_concurrent_foreign_key :knowledge_graph_enabled_namespaces, :namespaces,
      column: :namespace_id, on_delete: :nullify
  end

  def down
    with_lock_retries do
      remove_foreign_key :knowledge_graph_enabled_namespaces, column: :namespace_id
    end
  end
end
