# frozen_string_literal: true

class ChangeAiDuoChatEventsNullableColumns < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '18.0'

  def up
    change_column_null :ai_duo_chat_events, :organization_id, false
    change_column_null :ai_duo_chat_events, :personal_namespace_id, true
  end

  def down
    change_column_null :ai_duo_chat_events, :organization_id, true
    change_column_null :ai_duo_chat_events, :personal_namespace_id, false
  end
end
