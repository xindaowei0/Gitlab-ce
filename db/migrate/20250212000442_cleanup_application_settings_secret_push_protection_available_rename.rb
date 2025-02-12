# frozen_string_literal: true

class CleanupApplicationSettingsSecretPushProtectionAvailableRename < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  disable_ddl_transaction!

  def up
    cleanup_concurrent_column_rename :application_settings, :pre_receive_secret_detection_enabled,
      :secret_push_protection_available
  end

  def down
    undo_cleanup_concurrent_column_rename :application_settings, :pre_receive_secret_detection_enabled,
      :secret_push_protection_available
  end
end
