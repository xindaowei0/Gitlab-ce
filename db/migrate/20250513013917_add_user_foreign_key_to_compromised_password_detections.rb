# frozen_string_literal: true

class AddUserForeignKeyToCompromisedPasswordDetections < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.0'

  def up
    add_concurrent_foreign_key :compromised_password_detections, :users, column: :user_id, on_delete: :cascade,
      reverse_lock_order: true
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :compromised_password_detections, column: :user_id, reverse_lock_order: true
    end
  end
end
