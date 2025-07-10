# frozen_string_literal: true

class AddSlashCommandAndPromptToAiCatalogItems < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.2'

  def up
    add_column :ai_catalog_items, :slash_command, :text, null: true, if_not_exists: true
    add_column :ai_catalog_items, :prompt, :text, null: true, if_not_exists: true

    add_text_limit :ai_catalog_items, :slash_command, 100
    add_text_limit :ai_catalog_items, :prompt, 10_000
  end

  def down
    remove_column :ai_catalog_items, :slash_command, if_exists: true
    remove_column :ai_catalog_items, :prompt, if_exists: true
  end
end
