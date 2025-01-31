# frozen_string_literal: true

class CreateMergeRequestsApprovalRulesUsers < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :merge_requests_approval_rules_users do |t| # -- Some Reason
      t.belongs_to(
        :approval_rule,
        foreign_key: { to_table: :merge_requests_approval_rules, on_delete: :cascade },
        index: { name: 'index_approval_rules_users_on_approval_rule_id' },
        null: false
      )
      t.belongs_to(
        :user,
        foreign_key: { to_table: :users, on_delete: :cascade },
        null: false
      )

      t.timestamps_with_timezone null: false
    end
  end
end
