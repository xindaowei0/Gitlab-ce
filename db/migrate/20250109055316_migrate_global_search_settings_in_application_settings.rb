# frozen_string_literal: true

class MigrateGlobalSearchSettingsInApplicationSettings < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.9'

  class ApplicationSetting < MigrationRecord
    self.table_name = 'application_settings'
  end

  def up
    return unless Gitlab.ee? # global_search_settings available only in EE version

    ApplicationSetting.reset_column_information

    application_setting = ApplicationSetting.last
    return if application_setting.nil? || application_setting.global_search_settings.any?

    # rubocop:disable Gitlab/FeatureFlagWithoutActor -- Does not execute in user context
    global_search_settings = {
      global_search_code_tab: Feature.enabled?(:global_search_code_tab, type: :ops),
      global_search_commits_tab: Feature.enabled?(:global_search_commits_tab, type: :ops),
      global_search_merge_requests_tab: Feature.enabled?(:global_search_merge_requests_tab, type: :ops),
      global_search_wiki_tab: Feature.enabled?(:global_search_wiki_tab, type: :ops),
      global_search_users_tab: Feature.enabled?(:global_search_users_tab, type: :ops),
      global_search_snippet_titles_tab: Feature.enabled?(:global_search_snippet_titles_tab, type: :ops)
    }
    # rubocop:enable Gitlab/FeatureFlagWithoutActor
    application_setting.update!(global_search_settings: global_search_settings)
  end

  def down
    # No op
  end
end
