# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class SelfHostedSentNotificationsCleanup < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '16.9'

  TABLE = :sent_notifications
  COLUMNS = [:id]

  def up
    cleanup_conversion_of_integer_to_bigint(TABLE, COLUMNS)
  end

  def down
    # No-op
  end
end
