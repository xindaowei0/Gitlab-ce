# frozen_string_literal: true

class RemoveUsersSubscriptionUserAddOnAssignmentsUserIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.1'
  disable_ddl_transaction!

  FOREIGN_KEY_NAME = "fk_724c2df9a8"

  def up
    with_lock_retries do
      remove_foreign_key_if_exists(:subscription_user_add_on_assignments, :users,
        name: FOREIGN_KEY_NAME, reverse_lock_order: true)
    end
  end

  def down
    add_concurrent_foreign_key(:subscription_user_add_on_assignments, :users,
      name: FOREIGN_KEY_NAME, column: :user_id,
      target_column: :id, on_delete: :cascade)
  end
end
