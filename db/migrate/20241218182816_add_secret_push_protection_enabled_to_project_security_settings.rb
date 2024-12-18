# frozen_string_literal: true

class AddSecretPushProtectionEnabledToProjectSecuritySettings < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    add_column :project_security_settings, :secret_push_protection_enabled, :boolean, default: false, null: false
  end
end
