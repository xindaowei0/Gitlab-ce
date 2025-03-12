# frozen_string_literal: true

class AddHostToOrganizations < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  def up
    with_lock_retries do
      add_column :organizations, :host, :text, null: true, if_not_exists: true
    end
    add_concurrent_index :organizations, :host, unique: true
  end

  def down
    remove_column :organizations, :host
    remove_concurrent_index :organizations, :host, unique: true
  end
end
