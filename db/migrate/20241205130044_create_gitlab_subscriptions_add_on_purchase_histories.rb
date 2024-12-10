# frozen_string_literal: true

class CreateGitlabSubscriptionsAddOnPurchaseHistories < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  NAMESPACE_INDEX_NAME = 'index_add_on_purchase_histories_on_namespace_id'
  ADD_ON_INDEX_NAME = 'index_add_on_purchase_histories_on_add_on_id'

  def change
    create_table :gitlab_subscriptions_add_on_purchase_histories do |t|
      t.timestamps_with_timezone null: false
      t.integer :quantity, null: false
      t.text :purchase_xid, limit: 255, null: false
      t.date :started_at, null: false
      t.date :expires_on, null: false
      t.boolean :trial, default: false, null: false

      t.bigint :namespace_id
      t.bigint :subscription_add_on_id, null: false

      t.index :namespace_id, name: NAMESPACE_INDEX_NAME
      t.index :subscription_add_on_id, name: ADD_ON_INDEX_NAME
    end
  end
end
