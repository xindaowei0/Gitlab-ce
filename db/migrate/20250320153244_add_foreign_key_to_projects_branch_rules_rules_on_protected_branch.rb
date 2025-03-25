# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddForeignKeyToProjectsBranchRulesRulesOnProtectedBranch < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :projects_branch_rules_rules,
      :protected_branches,
      column: :protected_branch_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :projects_branch_rules_rules, column: :protected_branch_id
    end
  end
end
