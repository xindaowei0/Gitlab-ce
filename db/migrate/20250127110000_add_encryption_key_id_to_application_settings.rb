# frozen_string_literal: true

class AddEncryptionKeyIdToApplicationSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  def up
    with_lock_retries do
      add_column :application_settings, :encryption_key_id, :bigint, if_not_exists: true
    end
  end

  def down
    with_lock_retries do
      remove_column :application_settings, :encryption_key_id, if_exists: true
    end
  end
end
