# frozen_string_literal: true

class AddDefaultDarkSyntaxHighlightingThemeToApplicationSettings < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    add_column :application_settings, :default_dark_syntax_highlighting_theme, :integer, default: 2, null: false
  end
end
