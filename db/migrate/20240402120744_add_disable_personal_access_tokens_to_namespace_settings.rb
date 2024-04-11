# frozen_string_literal: true

class AddDisablePersonalAccessTokensToNamespaceSettings < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '16.11'

  def change
    add_column :namespace_settings, :disable_personal_access_tokens, :boolean, default: false, null: false
  end
end
