# frozen_string_literal: true

class AddReferencesBetweenSystemHooksAndWebhooks < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  def up
    with_lock_retries do
      add_column :system_hooks, :web_hook_id, :bigint, if_not_exists: true
      add_column :web_hooks, :system_hook_id, :bigint, if_not_exists: true
    end

    add_concurrent_index :system_hooks, :web_hook_id, unique: true
    add_concurrent_index :web_hooks, :system_hook_id, unique: true

    add_concurrent_foreign_key :system_hooks, :web_hooks, column: :web_hook_id
    add_concurrent_foreign_key :web_hooks, :system_hooks, column: :system_hook_id
  end

  def down
    with_lock_retries do
      remove_column :system_hooks, :web_hook_id
      remove_column :web_hooks, :system_hook_id
    end
  end
end
