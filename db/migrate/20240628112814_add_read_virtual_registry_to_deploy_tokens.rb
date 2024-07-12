# frozen_string_literal: true

class AddReadVirtualRegistryToDeployTokens < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.2'

  def up
    with_lock_retries do
      add_column :deploy_tokens, :read_virtual_registry, :boolean, default: false, null: false
    end
  end

  def down
    with_lock_retries do
      remove_column :deploy_tokens, :read_virtual_registry
    end
  end
end
