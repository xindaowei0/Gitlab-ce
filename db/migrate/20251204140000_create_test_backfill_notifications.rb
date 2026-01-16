# frozen_string_literal: true

class CreateTestBackfillNotifications < Gitlab::Database::Migration[2.3]
  milestone '17.8'

  def change
    create_table :test_backfill_notifications do |t| # rubocop: disable Migration/EnsureFactoryForTable -- Some reason.
      t.bigint :test_backfill_notification_id, null: false
      t.bigint :project_id, null: false
      t.timestamps_with_timezone null: false

      t.index :project_id, name: 'index_test_backfill_notifications_on_project_id'
    end
  end
end
