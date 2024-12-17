# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RenamePreReceiveSecretDetectionEnabledToSecretPushProtectionEnabled < Gitlab::Database::Migration[2.2]
  milestone '17.7'
  disable_ddl_transaction!

  def up
    rename_column_concurrently :project_security_settings, :pre_receive_secret_detection_enabled,
      :secret_push_protection_enabled
  end

  def down
    undo_rename_column_concurrently :project_security_settings, :pre_receive_secret_detection_enabled,
      :secret_push_protection_enabled
  end
end
