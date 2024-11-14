# frozen_string_literal: true

class AddSecretDetectionServiceAuthTokenToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone "17.6"

  def up
    unless column_exists?(:application_settings, :encrypted_secret_detection_service_auth_token) # rubocop:disable  Style/GuardClause -- Need to ensure both columns are there
      add_column :application_settings, :encrypted_secret_detection_service_auth_token, :binary
    end

    unless column_exists?(:application_settings, :encrypted_secret_detection_service_auth_token_iv) # rubocop:disable  Style/GuardClause -- Need to ensure both columns are there
      add_column :application_settings, :encrypted_secret_detection_service_auth_token_iv, :binary
    end
  end

  def down
    remove_column :application_settings, :encrypted_secret_detection_service_auth_token, if_exists: true
    remove_column :application_settings, :encrypted_secret_detection_service_auth_token_iv, if_exists: true
  end
end
