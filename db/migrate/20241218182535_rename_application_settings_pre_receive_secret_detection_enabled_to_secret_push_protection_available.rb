# frozen_string_literal: true

class RenameApplicationSettingsPreReceiveSecretDetectionEnabledToSecretPushProtectionAvailable < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  disable_ddl_transaction!

  def up
    rename_column_concurrently :application_settings, :pre_receive_secret_detection_enabled,
      :secret_push_protection_available
  end

  def down
    undo_rename_column_concurrently :application_settings, :pre_receive_secret_detection_enabled,
      :secret_push_protection_available
  end
end
