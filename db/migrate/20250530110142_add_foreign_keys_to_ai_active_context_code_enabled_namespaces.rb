# frozen_string_literal: true

class AddForeignKeysToAiActiveContextCodeEnabledNamespaces < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :ai_active_context_code_enabled_namespaces, :namespaces,
      column: :namespace_id,
      on_delete: :cascade

    add_concurrent_foreign_key :ai_active_context_code_enabled_namespaces, :ai_active_context_connections,
      column: :connection_id,
      on_delete: :cascade
  end

  def down
    remove_foreign_key :ai_active_context_code_enabled_namespaces, column: :connection_id
    remove_foreign_key :ai_active_context_code_enabled_namespaces, column: :namespace_id
  end
end
