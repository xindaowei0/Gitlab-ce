# frozen_string_literal: true

class AddEncryptedSharedSecretToExternalStatusChecks < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def change
    add_column :external_status_checks, :encrypted_shared_secret, :binary
    add_column :external_status_checks, :encrypted_shared_secret_iv, :binary
  end

  def down
    remove_column :external_status_checks, :encrypted_shared_secret_iv, :binary
    remove_column :external_status_checks, :encrypted_shared_secret_iv, :binary
  end
end
