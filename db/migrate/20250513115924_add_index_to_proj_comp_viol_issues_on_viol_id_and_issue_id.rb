# frozen_string_literal: true

class AddIndexToProjCompViolIssuesOnViolIdAndIssueId < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  INDEX_NAME = 'idx_proj_comp_viol_issues_on_viol_id_issue_id'

  def up
    add_concurrent_index :project_compliance_violations_issues, [:project_compliance_violation_id, :issue_id],
      name: INDEX_NAME, unique: true
  end

  def down
    remove_concurrent_index_by_name :project_compliance_violations_issues, INDEX_NAME
  end
end
