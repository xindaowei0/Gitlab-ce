# frozen_string_literal: true

class AddNamespaceSettingLockTokenExpiryNotifyInherited < Gitlab::Database::Migration[2.2]
  milestone '17.6'

  # not using the CascadingNamespaceSettings helper, since the setting column already exists
  # and instance setting is in a JSONB column
  def change
    add_column :namespace_settings, :lock_token_expiry_notify_inherited, :boolean, default: false, null: false
  end
end
