# frozen_string_literal: true

class MoveAddExternalClassificationAuthorizationSettingsToApplictionSettingsToCore < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  disable_ddl_transaction!

  def up
    unless column_exists?(:application_settings,
                          :external_authorization_service_enabled)
      add_column_with_default :application_settings,
                              :external_authorization_service_enabled,
                              :boolean,
                              default: false
    end

    unless column_exists?(:application_settings,
                          :external_authorization_service_url)
      add_column :application_settings,
                 :external_authorization_service_url,
                 :string
    end

    unless column_exists?(:application_settings,
                          :external_authorization_service_default_label)
      add_column :application_settings,
                 :external_authorization_service_default_label,
                 :string
    end
  end

  def down
    if column_exists?(:application_settings,
                      :external_authorization_service_default_label)
      remove_column :application_settings,
                    :external_authorization_service_default_label
    end

    if column_exists?(:application_settings,
                      :external_authorization_service_url)
      remove_column :application_settings,
                    :external_authorization_service_url
    end

    if column_exists?(:application_settings,
                      :external_authorization_service_enabled)
      remove_column :application_settings,
                    :external_authorization_service_enabled
    end
  end
end
