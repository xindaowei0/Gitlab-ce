# frozen_string_literal: true

class AddEditorExtensionsToApplicationSettings < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def up
    add_column :application_settings, :editor_extensions, :jsonb, default: {}, null: false
  end

  def down
    remove_column :application_settings, :editor_extensions, if_exists: true
  end
end
