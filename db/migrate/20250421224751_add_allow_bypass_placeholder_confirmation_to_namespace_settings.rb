# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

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
