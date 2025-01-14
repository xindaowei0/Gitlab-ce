# frozen_string_literal: true

class RenamePreReceiveSecretDetectionEnabledToSecretPushProtectionEnabled < Gitlab::Database::Migration[2.2]
  milestone '17.8'
  disable_ddl_transaction!

  TABLE = :project_security_settings

  def up
    rename_column TABLE, :pre_receive_secret_detection_enabled, :secret_push_protection_enabled
  end

  def down
    undo_rename_column TABLE, :pre_receive_secret_detection_enabled, :secret_push_protection_enabled
  end
end
