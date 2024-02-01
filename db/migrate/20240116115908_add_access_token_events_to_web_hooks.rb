# frozen_string_literal: true

class AddAccessTokenEventsToWebHooks < Gitlab::Database::Migration[2.2]
  milestone '16.9'

  enable_lock_retries!

  def change
    add_column :web_hooks, :resource_access_token_events, :boolean, null: false, default: false
  end
end
