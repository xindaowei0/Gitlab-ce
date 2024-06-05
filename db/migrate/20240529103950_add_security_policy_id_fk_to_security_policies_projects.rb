# frozen_string_literal: true

class AddSecurityPolicyIdFkToSecurityPoliciesProjects < Gitlab::Database::Migration[2.2]
  milestone '17.1'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :security_policies_projects, :security_policies, column: :security_policy_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :security_policies_projects, column: :security_policy_id
    end
  end
end
