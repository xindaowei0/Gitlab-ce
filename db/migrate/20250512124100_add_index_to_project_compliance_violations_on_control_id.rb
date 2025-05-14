# frozen_string_literal: true

class AddIndexToProjectComplianceViolationsOnControlId < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  CONTROL_ID_INDEX_NAME = 'idx_project_compliance_violations_on_control_id'

  def up
    add_concurrent_index :project_compliance_violations, :compliance_requirements_control_id,
      name: CONTROL_ID_INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :project_compliance_violations, CONTROL_ID_INDEX_NAME
  end
end
