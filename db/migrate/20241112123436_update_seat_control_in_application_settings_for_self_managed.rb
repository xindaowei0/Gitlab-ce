# frozen_string_literal: true

class UpdateSeatControlInApplicationSettingsForSelfManaged < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  enable_lock_retries!
  milestone '17.6'

  def up
    return if Gitlab.com?

    execute <<~SQL
      UPDATE application_settings
      SET user_seat_management = jsonb_build_object(
        'seat_control', CASE WHEN new_user_signups_cap IS NULL THEN 0 ELSE 1 END
      );
    SQL
  end

  def down
    # no-op
  end
end
