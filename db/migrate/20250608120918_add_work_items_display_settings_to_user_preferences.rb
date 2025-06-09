# frozen_string_literal: true

class AddWorkItemsDisplaySettingsToUserPreferences < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  CONSTRAINT_NAME = 'check_work_items_display_settings_is_hash'

  def up
    with_lock_retries do
      add_column :user_preferences, :work_items_display_settings, :jsonb, default: {}, null: false
    end

    add_check_constraint :user_preferences, "(jsonb_typeof(work_items_display_settings) = 'object')",
      CONSTRAINT_NAME
  end

  def down
    remove_check_constraint :user_preferences, CONSTRAINT_NAME

    with_lock_retries do
      remove_column :user_preferences, :work_items_display_settings
    end
  end
end
