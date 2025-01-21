# frozen_string_literal: true

class AddAiCodeSuggestionsForeignKey < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  def up
    add_concurrent_foreign_key :ai_code_suggestion_events, :namespaces, column: :personal_namespace_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :ai_code_suggestion_events, column: :personal_namespace_id
    end
  end
end
