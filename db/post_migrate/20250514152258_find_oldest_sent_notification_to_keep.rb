# frozen_string_literal: true

class FindOldestSentNotificationToKeep < Gitlab::Database::Migration[2.3]
  BATCH_SIZE = 100_000

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '18.1'

  class MigrationIssue < MigrationRecord
    self.table_name = :issues
  end

  def up
    two_years_ago = 2.months.ago
    sent_notifications = define_batchable_model(:sent_notifications)

    relevant_notification = sent_notifications.each_batch(of: BATCH_SIZE, order: :desc) do |sub_batch|
      sent_notification = sub_batch.first

      break sent_notification if created_before_two_years?(sub_batch, two_years_ago)
    end

    start_notification = relevant_notification || sent_notifications.order(:id).first

    say("****** Start ID to keep: #{start_notification.id} *****")

    connection.execute(
      <<~SQL
        INSERT INTO temp_sent_notifications_backfill_start_ids
          (sent_notification_id_for_deletion) VALUES (#{start_notification.id})
      SQL
    )
  end

  def down
    # no-op
  end

  private

  def created_before_two_years?(sub_batch, relevant_date)
    first_issue_notification = sub_batch.first(100).find { |notification| notification.noteable_type == 'Issue' }
    return false unless first_issue_notification

    MigrationIssue.find_by(id: first_issue_notification.noteable_id)&.created_at&.before?(relevant_date)
  end
end
