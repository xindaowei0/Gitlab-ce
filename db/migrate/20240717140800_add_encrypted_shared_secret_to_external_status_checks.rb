# frozen_string_literal: true

class AddEncryptedSharedSecretToExternalStatusChecks < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '17.2'

  def up
    add_column :external_status_checks, :encrypted_shared_secret, :binary
    add_column :external_status_checks, :encrypted_shared_secret_iv, :binary
  end

  def down
    remove_column :external_status_checks, :encrypted_shared_secret_iv, :binary
    remove_column :external_status_checks, :encrypted_shared_secret_iv, :binary
  end
end
