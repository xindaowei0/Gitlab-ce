# frozen_string_literal: true

class QueueBackfillNewAuditEventTables < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  MIGRATION = "BackfillNewAuditEventTables"

  def up
    # no-op because the original migration started failing with Sidekiq::Shutdown,
  end

  def down
    # no-op because the original migration started failing with Sidekiq::Shutdown,
  end
end
