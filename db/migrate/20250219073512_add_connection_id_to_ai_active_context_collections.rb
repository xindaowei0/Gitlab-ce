# frozen_string_literal: true

class AddConnectionIdToAiActiveContextCollections < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  def up
    add_column :ai_active_context_collections, :connection_id, :bigint, on_delete: :cascade
    add_concurrent_foreign_key :ai_active_context_collections, :ai_active_context_connections, column: :connection_id
  end

  def down
    with_lock_retries do
      remove_foreign_key :ai_active_context_collections, column: :connection_id
    end

    remove_column :ai_active_context_collections, :connection_id
  end
end
