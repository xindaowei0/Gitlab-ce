# frozen_string_literal: true

class AddSecretDetectionServiceAuthTokenToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '17.5'
  disable_ddl_transaction!

  def change
    add_column :application_settings, :secret_detection_service_auth_token, :text, null: false, default: ''
    add_text_limit :application_settings, :secret_detection_service_auth_token, 255
  end
end
