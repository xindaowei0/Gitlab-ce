# frozen_string_literal: true

class MigrateAnonymousSearchesFlagToApplicationSettingsV2 < Gitlab::Database::Migration[2.3]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '18.1'

  class ApplicationSetting < MigrationRecord
    self.table_name = 'application_settings'
  end

  def up
    ApplicationSetting.reset_column_information

    application_setting = ApplicationSetting.last
    return unless application_setting

    search_settings = application_setting.search
    # rubocop:disable Gitlab/FeatureFlagWithoutActor -- Does not execute in user context
    search_settings[:anonymous_searches_allowed] = Feature.enabled?(:allow_anonymous_searches) # rubocop:disable Migration/PreventFeatureFlagsUsage -- helper is buggy right now
    # rubocop:enable Gitlab/FeatureFlagWithoutActor
    application_setting.update_columns(search: search_settings, updated_at: Time.current)
  end

  def down
    application_setting = ApplicationSetting.last
    return unless application_setting

    search_settings_hash = application_setting.search
    search_settings_hash.delete('anonymous_searches_allowed')
    application_setting.update_column(:search, search_settings_hash)
  end
end
