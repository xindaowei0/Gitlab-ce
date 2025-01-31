# frozen_string_literal: true

class CreateMergeRequestsApprovalRulesProjects < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :merge_requests_approval_rules_projects do |t| # -- Some Reason
      t.belongs_to(
        :approval_rule,
        foreign_key: { to_table: :merge_requests_approval_rules },
        index: { name: 'index_approval_rules_project_on_approval_rule_id' },
        null: false
      )
      t.belongs_to(
        :project,
        foreign_key: { to_table: :projects, on_delete: :cascade },
        index: { name: 'index_approval_rules_project_on_project_id' },
        null: false
      )

      t.timestamps_with_timezone null: false
    end
  end
end
