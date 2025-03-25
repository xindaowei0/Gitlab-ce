# frozen_string_literal: true

class IndexProjectsBranchRulesRulesOnProtectedBranch < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!
  TABLE_NAME = :projects_branch_rules_rules
  INDEX_NAME = 'index_project_branch_rules_rules_on_unq_project_id'

  def up
    add_concurrent_index(
      TABLE_NAME,
      :project_id,
      unique: true,
      name: INDEX_NAME,
      where: 'protected_branch_id IS NULL')
  end

  def down
    remove_concurrent_index_by_name TABLE_NAME, name: INDEX_NAME
  end
end
