# frozen_string_literal: true

class CreateArkoseSessions < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :arkose_sessions do |t|
      t.timestamps_with_timezone null: false
      t.references :user, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.text :arkose_session_xid, limit: 64, null: false
      t.jsonb :data, default: {}, null: false

      t.index [:user_id, :arkose_session_xid], name: 'unique_arkose_sessions_on_xid_and_user_id', unique: true
    end
  end
end
