# frozen_string_literal: true

class AddUserBroadcastMessagesTable < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def up
    create_table :user_broadcast_message_dismissals do |t|
      t.bigint :user_id, null: false
      t.bigint :broadcast_message_id, null: false
      t.timestamps_with_timezone null: false

      t.index :user_id
      t.index :broadcast_message_id
    end
  end

  def down
    drop_table :user_broadcast_message_dismissals
  end
end
