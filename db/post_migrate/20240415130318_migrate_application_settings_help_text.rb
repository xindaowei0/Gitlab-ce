# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on when/how to queue batched background migrations

# Update below commented lines with appropriate values.

class MigrateApplicationSettingsHelpText < Gitlab::Database::Migration[2.2]
  milestone '17.0'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  class MigrationApplicationSetting < MigrationRecord
    self.table_name = 'application_settings'
  end

  def up
    count = MigrationApplicationSetting.count

    if count != 1
      ::Gitlab::BackgroundMigration::Logger.error(
        message: "There is more or less than 1 ApplicationSettings record (#{count} records)."
      )

      return
    end

    setting = MigrationApplicationSetting.last
    sign_in_text = setting.sign_in_text
    help_text = setting.help_text

    return if sign_in_text.blank? && help_text.blank?

    # there should be only 1 appearances record but if there is data incosistency
    # and there are more, it is ok to change all of them

    # we don't have help_text_html so
    # we need to set description_html to nil so that it is regenerated when the field is requestes
    execute(<<~SQL)
      UPDATE appearances SET description = CONCAT_WS('\n\n', NULLIF(description, ''),  NULLIF('#{sign_in_text}', ''), NULLIF('#{help_text}', '')), description_html = NULL
    SQL
  end

  # one-way migration
  def down; end
end
