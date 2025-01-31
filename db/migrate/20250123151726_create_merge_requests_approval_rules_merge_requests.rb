# frozen_string_literal: true

class CreateMergeRequestsApprovalRulesMergeRequests < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :merge_requests_approval_rules_merge_requests do |t| # -- Some Reason
      t.belongs_to(
        :approval_rule,
        foreign_key: { to_table: :merge_requests_approval_rules },
        index: { name: 'index_approval_rules_merge_requests_on_approval_rule_id' },
        null: false
      )

      t.belongs_to(
        :merge_request,
        foreign_key: { to_table: :merge_requests, on_delete: :cascade },
        index: { name: 'index_approval_rules_merge_requests_on_merge_request_id' },
        null: false
      )

      t.timestamps_with_timezone null: false
    end
  end
end
