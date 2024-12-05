# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateGitlabSubscriptionsAddOnPurchaseHistories < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  NAMESPACE_INDEX_NAME = 'index_add_on_purchase_histories_on_namespace_id'

  def change
    create_table :gitlab_subscriptions_add_on_purchase_histories do |t|
      t.references :namespace,
        foreign_key: { on_delete: :cascade },
        null: false,
        index: { name: NAMESPACE_INDEX_NAME }

      t.timestamps_with_timezone null: false # TODO: why should we use this over t.timestamp?
      t.boolean :trial, default: false, null: false
      t.datetime_with_timezone :started_at, null: false
      t.datetime_with_timezone :expires_on, null: false
      t.integer :quantity, null: false
      t.bigint :subscription_add_on_id, null: false
      t.text :purchase_id, limit: 255, null: false
    end
  end
end
