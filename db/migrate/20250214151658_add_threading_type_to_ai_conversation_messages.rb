# frozen_string_literal: true

class AddThreadingTypeToAiConversationMessages < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!

  INDEX_NAME = 'index_ai_conversation_messages_on_threading_type'

  def up
    add_column :ai_conversation_messages, :threading_type, :text, null: false, default: 'single_threaded',
      if_not_exists: true
    add_text_limit :ai_conversation_messages, :threading_type, 255

    add_concurrent_index :ai_conversation_messages, :threading_type, name: INDEX_NAME
  end

  def down
    remove_column :ai_conversation_messages, :threading_type, if_exists: true
    remove_concurrent_index_by_name :ai_conversation_messages, INDEX_NAME
  end
end
