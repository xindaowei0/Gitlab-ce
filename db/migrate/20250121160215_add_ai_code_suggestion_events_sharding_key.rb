# frozen_string_literal: true

class AddAiCodeSuggestionEventsShardingKey < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def up
    add_column :ai_code_suggestion_events, :personal_namespace_id, :bigint
  end

  def down
    remove_column :ai_code_suggestion_events, :personal_namespace_id
  end
end
