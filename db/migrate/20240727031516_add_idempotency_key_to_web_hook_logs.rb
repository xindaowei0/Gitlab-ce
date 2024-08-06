# frozen_string_literal: true

class AddIdempotencyKeyToWebHookLogs < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def change
    add_column :web_hook_logs, :idempotency_key, :uuid
  end
end
