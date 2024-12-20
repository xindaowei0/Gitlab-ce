# frozen_string_literal: true

class AddBranchNameToAiCodeSuggestionEvents < Gitlab::Database::Migration[2.2]
  milestone '17.8'
  disable_ddl_transaction!

  def up
    with_lock_retries do
      add_column :ai_code_suggestion_events, :branch_name, :text, if_not_exists: true
    end

    add_text_limit :ai_code_suggestion_events, :branch_name, 260
  end

  def down
    with_lock_retries do
      remove_column :ai_code_suggestion_events, :branch_name, if_exists: true
    end
  end
end
