# frozen_string_literal: true

class AddTextEditorOptionToUserPreferences < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    add_column :user_preferences, :text_editor, :integer, default: nil, null: true
  end
end
