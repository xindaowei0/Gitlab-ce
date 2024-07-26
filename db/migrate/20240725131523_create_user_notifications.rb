# frozen_string_literal: true

class CreateUserNotifications < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def change
    create_table :user_notifications do |t|
      t.text :subject, null: false, limit: 1000
      t.text :body, null: false, limit: 10000
      t.boolean :read, null: false, default: false
      t.references :user, null: false, foreign_key: true

      t.timestamps_with_timezone null: false
    end
  end
end
