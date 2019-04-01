# frozen_string_literal: true

class MoveAddExternalAuthorizationServiceTimeoutToApplicationSettingsToCore < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  def up
    unless column_exists?(:application_settings,
                          :external_authorization_service_timeout)
      # We can use the regular `add_column` with a default since `application_settings`
      # is a small table.
      add_column :application_settings,
                 :external_authorization_service_timeout,
                 :float,
                 default: 0.5
    end
  end

  def down
    if column_exists?(:application_settings,
                      :external_authorization_service_timeout)
      remove_column :application_settings, :external_authorization_service_timeout
    end
  end
end
