# frozen_string_literal: true

class AddLastUsedIpToPersonalAccessTokens < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def change
    add_column :personal_access_tokens, :last_used_ip, :inet
  end
end
