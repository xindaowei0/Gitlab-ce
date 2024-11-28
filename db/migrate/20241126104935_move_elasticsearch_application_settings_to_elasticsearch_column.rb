# frozen_string_literal: true

class MoveElasticsearchApplicationSettingsToElasticsearchColumn < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    application_setting = ApplicationSetting.current_without_cache
    elasticsearch_settings = {}

    ApplicationSetting.column_names.grep(/^elasticsearch_/).each do |column_name|
      elasticsearch_settings[column_name] = application_setting.attribute_in_database(column_name)
    end

    application_setting.update_column(:elasticsearch, elasticsearch_settings)
  end

  def down
    ApplicationSetting.current_without_cache.update_column(:elasticsearch, {})
  end
end
