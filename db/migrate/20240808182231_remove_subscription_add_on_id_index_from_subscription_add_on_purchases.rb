# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveSubscriptionAddOnIdIndexFromSubscriptionAddOnPurchases < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.3'

  INDEX_NAME = 'index_subscription_add_on_purchases_on_subscription_add_on_id'

  def up
    remove_concurrent_index :subscription_add_on_purchases, :subscription_add_on_id,
      name: INDEX_NAME
  end

  def down
    add_concurrent_index :subscription_add_on_purchases, :subscription_add_on_id,
      name: INDEX_NAME
  end
end
