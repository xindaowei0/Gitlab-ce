# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddSecurityAndComplianceSettingsToApplicationSettings < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  CONSTRAINT_NAME = 'check_security_and_compliance_settings_is_hash'

  def up
    with_lock_retries do
      add_column :application_settings, :security_and_compliance_settings, :jsonb, default: {}, null: false
    end

    add_check_constraint :application_settings, "(jsonb_typeof(security_and_compliance_settings) = 'object')",
      CONSTRAINT_NAME
  end

  def down
    remove_check_constraint :application_settings, CONSTRAINT_NAME

    with_lock_retries do
      remove_column :application_settings, :security_and_compliance_settings
    end
  end
end
