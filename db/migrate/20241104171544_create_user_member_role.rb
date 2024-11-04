# frozen_string_literal: true

class CreateUserMemberRole < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  def change
    create_table :user_member_roles do |t|
      t.references :user, index: true, foreign_key: { on_delete: :cascade }, null: false
      t.bigint :member_role_id, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
