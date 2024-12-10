# frozen_string_literal: true

class AddAddOnToAddOnPurchaseHistory < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def up
    add_concurrent_foreign_key :gitlab_subscriptions_add_on_purchase_histories,
      :subscription_add_ons,
      column: :subscription_add_on_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :gitlab_subscriptions_add_on_purchase_histories, column: :subscription_add_on_id
    end
  end
end
