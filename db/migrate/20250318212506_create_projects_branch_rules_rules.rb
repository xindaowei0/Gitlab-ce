# frozen_string_literal: true

class CreateProjectsBranchRulesRules < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :projects_branch_rules_rules do |t|
      t.belongs_to :project, foreign_key: { on_delete: :cascade }, null: false, index: false
      t.belongs_to :protected_branch, index: { unique: true }
      t.boolean :prevent_author_approval, null: true
      t.boolean :prevent_committer_approval, null: true
      t.boolean :prevent_editing_approval_rules, null: true
      t.boolean :require_reauthentication_to_approve, null: true
      t.integer :approval_removals, default: 1, null: true, limit: 2
      t.integer :squash_option, default: 3, null: true

      t.timestamps_with_timezone null: true
    end
  end
end
