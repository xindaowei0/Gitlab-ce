# frozen_string_literal: true

class AddNamespaceToAddOnPurchaseHistory < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :gitlab_subscriptions_add_on_purchase_histories,
      :namespaces,
      column: :namespace_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :gitlab_subscriptions_add_on_purchase_histories, column: :namespace_id
    end
  end
end
