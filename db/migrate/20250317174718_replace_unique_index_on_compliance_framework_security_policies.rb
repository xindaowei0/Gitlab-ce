# frozen_string_literal: true

class ReplaceUniqueIndexOnComplianceFrameworkSecurityPolicies < Gitlab::Database::Migration[2.2]
  REMOVED_INDEX_NAME = "unique_compliance_framework_security_policies_framework_id"
  ADDED_INDEX_NAME = "unique_compliance_security_policies_security_policy_id"

  disable_ddl_transaction!

  milestone '17.11'

  def up
    add_concurrent_index :compliance_framework_security_policies,
      :security_policy_id,
      unique: true,
      name: ADDED_INDEX_NAME
    remove_concurrent_index_by_name :compliance_framework_security_policies, name: REMOVED_INDEX_NAME
  end

  def down
    add_concurrent_index :compliance_framework_security_policies,
      :security_policy_id,
      unique: true,
      name: REMOVED_INDEX_NAME
    remove_concurrent_index_by_name :compliance_framework_security_policies, name: ADDED_INDEX_NAME
  end
end
