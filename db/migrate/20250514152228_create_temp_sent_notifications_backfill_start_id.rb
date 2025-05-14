# frozen_string_literal: true

class CreateTempSentNotificationsBackfillStartId < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :temp_sent_notifications_backfill_start_ids do |t| # rubocop:disable Migration/EnsureFactoryForTable -- Temp table
      t.bigint :sent_notification_id_for_deletion, null: false
    end
  end
end
