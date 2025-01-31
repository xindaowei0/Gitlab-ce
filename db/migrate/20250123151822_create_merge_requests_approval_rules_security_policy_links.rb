# frozen_string_literal: true

class CreateMergeRequestsApprovalRulesSecurityPolicyLinks < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :merge_requests_approval_rules_security_policy_links do |t| # -- Some Reason
      t.belongs_to(
        :approval_rule,
        foreign_key: { to_table: :merge_requests_approval_rules },
        index: { name: 'index_approval_rules_sp_on_approval_rule_id' },
        null: false
      )
      t.belongs_to(
        :security_policy,
        foreign_key: { to_table: :security_policies, on_delete: :cascade },
        index: { name: 'index_approval_rules_on_approval_rule_sp_id' },
        null: false
      )

      t.timestamps_with_timezone null: false
    end
  end
end
