# frozen_string_literal: true

class AddEncryptionKeyIdForeignKeyToApplicationSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  def up
    add_concurrent_foreign_key :application_settings, :encryption_keys,
      column: :encryption_key_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :application_settings, column: :encryption_key_id
    end
  end
end
