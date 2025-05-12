# frozen_string_literal: true

class MigrateDelayDeleteOwnUserFeatureFlagToApplicationSetting < Gitlab::Database::Migration[2.3]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '18.1'

  def up
    return unless feature_flag_enabled?(:delay_delete_own_user)

    execute <<-SQL
      UPDATE application_settings
      SET anti_abuse_settings = COALESCE(anti_abuse_settings, '{}'::jsonb) ||
          '{"user_deletion_is_delayed": true}'::jsonb,
          updated_at = NOW()
    SQL
  end

  def down
    execute <<-SQL
      UPDATE application_settings
      SET anti_abuse_settings = anti_abuse_settings - 'user_deletion_is_delayed',
          updated_at = NOW()
    SQL
  end
end
