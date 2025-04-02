# frozen_string_literal: true

class AddNotNullConstraintToSecretPushProtectionEnabled < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_not_null_constraint :project_security_settings, :secret_push_protection_enabled
  end

  def down
    remove_not_null_constraint :project_security_settings, :secret_push_protection_enabled
  end
end
