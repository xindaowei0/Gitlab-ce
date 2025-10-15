# frozen_string_literal: true

class AddFrequentlyUsedEmojisToUserPreferences < Gitlab::Database::Migration[2.3]
  milestone '18.6'
  disable_ddl_transaction!

  def up
    with_lock_retries do
      add_column :user_preferences, :frequently_used_emojis, :text, default: '', null: false, if_not_exists: true
    end

    add_text_limit :user_preferences, :frequently_used_emojis, 2000 unless check_text_limit_exists?(:user_preferences,
      :frequently_used_emojis)
  end

  def down
    with_lock_retries do
      remove_column :user_preferences, :frequently_used_emojis, if_exists: true
    end
  end
end
