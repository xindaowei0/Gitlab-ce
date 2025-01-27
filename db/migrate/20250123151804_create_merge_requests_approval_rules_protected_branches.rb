# frozen_string_literal: true

class CreateMergeRequestsApprovalRulesProtectedBranches < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :merge_requests_approval_rules_protected_branches do |t| # -- Some Reason
      t.belongs_to(
        :approval_rule,
        foreign_key: { to_table: :merge_requests_approval_rules },
        index: { name: 'index_approval_rules_pb_on_approval_rule_id' },
        null: false
      )
      t.belongs_to(
        :protected_branch,
        foreign_key: { to_table: :protected_branches, on_delete: :cascade },
        index: { name: 'index_mr_approval_rules_pb_on_protected_branch_id' },
        null: false
      )

      t.timestamps_with_timezone null: false
    end
  end
end
