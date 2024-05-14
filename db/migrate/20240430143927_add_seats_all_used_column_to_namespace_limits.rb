# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddSeatsAllUsedColumnToNamespaceLimits < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def change
    add_column :namespace_limits, :last_seat_all_used_seats_notification_at, :datetime_with_timezone
  end
end
