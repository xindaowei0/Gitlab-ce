# frozen_string_literal: true

class AddFkToProjectComplianceViolationsIssues < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    add_concurrent_foreign_key :project_compliance_violations_issues, :issues, column: :issue_id, on_delete: :cascade
    add_concurrent_foreign_key :project_compliance_violations_issues, :project_compliance_violations,
      column: :project_compliance_violation_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :project_compliance_violations_issues, column: :issue_id
      remove_foreign_key_if_exists :project_compliance_violations_issues, column: :project_compliance_violation_id
    end
  end
end
