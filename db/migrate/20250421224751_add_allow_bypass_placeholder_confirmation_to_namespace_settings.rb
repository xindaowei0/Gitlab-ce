# frozen_string_literal: true

class AddAllowBypassPlaceholderConfirmationToNamespaceSettings < Gitlab::Database::Migration[2.2]
  milestone '18.0'
  disable_ddl_transaction!

  def up
    add_column :namespace_settings, :allow_bypass_placeholder_confirmation, :boolean, default: false, null: false
    add_column :namespace_settings, :allow_bypass_placeholder_confirmation_expires_at, :datetime_with_timezone,
      null: true
  end

  def down
    remove_column :namespace_settings, :allow_bypass_placeholder_confirmation
    remove_column :namespace_settings, :allow_bypass_placeholder_confirmation_expires_at
  end
end
