# frozen_string_literal: true

class AddMergeRequestRemindersTable < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def up
    create_table :merge_request_reminders do |t|
      t.bigint :merge_request_id, null: false
      t.bigint :user_id, null: false
      t.bigint :project_id, null: false
      t.text :message, limit: 1024
      t.datetime_with_timezone :created_at, null: false

      t.index :project_id
      t.index :user_id
      t.index :merge_request_id
    end
  end

  def down
    drop_table :merge_request_reminders
  end
end
