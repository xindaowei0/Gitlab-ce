# frozen_string_literal: true

class AddAiDuoChatEventsOrganizationId < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def up
    add_column :ai_duo_chat_events, :organization_id, :bigint
  end

  def down
    remove_column :ai_duo_chat_events, :organization_id, :bigint
  end
end
