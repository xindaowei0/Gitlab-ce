# frozen_string_literal: true

class RemoveSubscriptionAddOnPurchasesSubscriptionAddOnIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.1'
  disable_ddl_transaction!

  FOREIGN_KEY_NAME = "fk_410004d68b"

  def up
    with_lock_retries do
      remove_foreign_key_if_exists(:subscription_add_on_purchases, :subscription_add_ons,
        name: FOREIGN_KEY_NAME, reverse_lock_order: true)
    end
  end

  def down
    add_concurrent_foreign_key(:subscription_add_on_purchases, :subscription_add_ons,
      name: FOREIGN_KEY_NAME, column: :subscription_add_on_id,
      target_column: :id, on_delete: :cascade)
  end
end
