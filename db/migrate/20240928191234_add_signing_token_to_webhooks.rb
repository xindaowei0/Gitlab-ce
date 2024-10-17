# frozen_string_literal: true

class AddSigningTokenToWebhooks < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def up
    add_column :web_hooks, :encrypted_signing_token, :binary
    add_column :web_hooks, :encrypted_signing_token_iv, :binary
  end

  def down
    remove_column :web_hooks, :encrypted_signing_token
    remove_column :web_hooks, :encrypted_signing_token_iv
  end
end
