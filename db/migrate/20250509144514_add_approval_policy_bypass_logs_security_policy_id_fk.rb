# frozen_string_literal: true

class AddApprovalPolicyBypassLogsSecurityPolicyIdFk < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.0'

  def up
    add_concurrent_foreign_key :approval_policy_bypass_logs, :security_policies, column: :security_policy_id,
      on_delete: :nullify
  end

  def down
    with_lock_retries do
      remove_foreign_key :approval_policy_bypass_logs, column: :nullify
    end
  end
end
