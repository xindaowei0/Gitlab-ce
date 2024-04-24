# frozen_string_literal: true

class EmptyApprovalPolicyRules < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!
  milestone '17.0'

  class SecurityApprovalPolicyRule < MigrationRecord
    self.table_name = 'approval_policy_rules'
  end

  def up
    SecurityApprovalPolicyRule.delete_all
  end

  def down; end
end
