# frozen_string_literal: true

class AddAuditEventsEnabledToNamespacePackageSettings < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.10'

  def up
    with_lock_retries do
      add_column :namespace_package_settings, :audit_events_enabled, :boolean, default: false, null: false,
        if_not_exists: true
    end
  end

  def down
    with_lock_retries do
      remove_column :namespace_package_settings, :audit_events_enabled, if_exists: true
    end
  end
end
