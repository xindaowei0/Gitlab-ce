# frozen_string_literal: true

class TopicCacheMarkdownField < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.6'

  def up
    change_table :topics do |t|
      t.integer :cached_markdown_version, null: true
      t.text :description_html, null: true
    end

    add_text_limit :topics, :description_html, 50_000
  end

  def down
    remove_columns :topics, :cached_markdown_version, :description_html
  end
end
