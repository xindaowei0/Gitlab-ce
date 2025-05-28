# frozen_string_literal: true

class AddIdxTmpApprovalProjectRulesFromSelectivePolicy < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  INDEX_NAME = 'idx_tmp_approval_project_rules_from_selective_policy'

  def up
    add_concurrent_index(
      :approval_project_rules,
      %i[id project_id],
      name: INDEX_NAME,
      where: 'scan_result_policy_id IS NOT NULL AND applies_to_all_protected_branches IS FALSE'
    )
  end

  def down
    remove_concurrent_index_by_name(:approval_project_rules, INDEX_NAME)
  end
end
