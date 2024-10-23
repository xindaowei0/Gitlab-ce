# frozen_string_literal: true

class CreateChatHistory < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    create_table :ai_threads do |t|
      t.references :user, index: true, foreign_key: { on_delete: :cascade }, null: false
      t.integer :type, limit: 2, null: false
      t.timestamps_with_timezone null: false
    end

    create_table :ai_messages do |t|
      t.references :thread, index: true, foreign_key: { to_table: :ai_threads, on_delete: :cascade }, null: false
      t.jsonb :extras, default: {}, null: false
      t.jsonb :errors, default: {}, null: false
      t.text :request_id, null: false
      t.integer :role, limit: 2, null: false
      t.text :content, null: false, limit: 512.kilobytes
      t.timestamps_with_timezone null: false
    end
  end
end
