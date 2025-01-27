# frozen_string_literal: true

class CreateMergeRequestsApprovalRules < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :merge_requests_approval_rules do |t|
      t.integer :approvals_required, null: false, default: 0
      t.text :name, limit: 255, null: false
      t.integer :rule_type, null: false, default: 0
      t.integer :origin, null: false, default: 0

      t.belongs_to(
        :source_rule,
        foreign_key: { to_table: :merge_requests_approval_rules, on_delete: :nullify },
        index: { name: 'index_approval_rules_on_source_rule_id' },
        null: true
      )

      t.timestamps_with_timezone null: false
    end
  end
end
