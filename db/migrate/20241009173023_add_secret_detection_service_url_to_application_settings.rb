# frozen_string_literal: true

class AddSecretDetectionServiceUrlToApplicationSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.5'

  def change
    add_column :application_settings, :secret_detection_service_url, :text, default: "", null: false
    add_text_limit :application_settings, :secret_detection_service_url, 255
  end
end
