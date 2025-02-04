# frozen_string_literal: true

class AddForeignKeyToAiConversationMessages < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  def up
    add_concurrent_foreign_key :ai_conversation_messages,
      :ai_conversation_threads,
      column: :thread_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :ai_conversation_messages, column: :thread_id
    end
  end
end
