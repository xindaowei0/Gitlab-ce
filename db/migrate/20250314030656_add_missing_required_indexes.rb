# frozen_string_literal: true

class AddMissingRequiredIndexes < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!

  def up
    # These were never added when we added the foreign keys. There was an assumption that they would be covered by
    # composite indexes, but the composite index in question did not start with this column so it would not have worked.
    add_concurrent_index :subscription_add_on_purchases, :subscription_add_on_id,
      name: :idx_subscription_add_on_purchases_on_subscription_add_on_id
    add_concurrent_index :slack_integrations_scopes, :slack_api_scope_id,
      name: :idx_slack_integrations_scopes_on_slack_api_scope_id

    # This index was also missing. I think it's possible that we decided we didn't need this due to not deleting rows
    # from application_setting_terms (and thus no concerns of slow cascading deletes) but still it's the only exception
    # to our foreign key rule in the whole application. Since we really do not want to add new indexes to the users
    # table it seemed safer to just remove the foreign key constraint. If it's just being enforced on INSERT/UPDATE this
    # is no worse than what we have accepted for loose foreign keys anyway.
    with_lock_retries do
      remove_foreign_key_if_exists(:users,
        :application_setting_terms,
        column: :accepted_term_id,
        on_delete: :cascade,
        name: :fk_789cd90b35)
    end
  end

  def down
    remove_concurrent_index_by_name :subscription_add_on_purchases,
      :idx_subscription_add_on_purchases_on_subscription_add_on_id
    remove_concurrent_index_by_name :slack_integrations_scopes, :idx_slack_integrations_scopes_on_slack_api_scope_id
    remove_concurrent_index_by_name :users, :idx_users_on_application_setting_terms
    add_concurrent_foreign_key :users, :application_setting_terms, column: :accepted_term_id, on_delete: :cascade,
      name: :fk_789cd90b35
  end
end
