# frozen_string_literal: true

class UpdateConstraintsForSecurityPolicySettings < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.2'

  def up
    with_lock_retries do
      change_column_null :security_policy_settings, :organization_id, false
    end

    add_concurrent_foreign_key :security_policy_settings, :namespaces, column: :csp_namespace_id, on_delete: :nullify
  end

  def down
    with_lock_retries do
      change_column_null :security_policy_settings, :organization_id, true
    end

    remove_foreign_key_if_exists :security_policy_settings, column: :csp_namespace_id
  end
end
