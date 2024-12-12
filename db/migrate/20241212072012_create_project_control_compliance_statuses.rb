# frozen_string_literal: true

class CreateProjectControlComplianceStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  INDEX_PROJECT_ID = 'idx_project_control_statuses_on_project_id'
  INDEX_NAMESPACE_ID = 'idx_project_control_statuses_on_namespace_id'
  INDEX_COMPLIANCE_REQUIREMENT_ID = 'idx_project_control_statuses_on_requirement_id'
  INDEX_COMPLIANCE_REQUIREMENTS_CONTROL_ID = 'idx_project_control_statuses_on_control_id'

  def change
    create_table :project_control_compliance_statuses do |t|
      t.timestamps_with_timezone null: false

      t.integer :status, limit: 2, null: false

      t.bigint :project_id, null: false
      t.bigint :namespace_id, null: false
      t.bigint :compliance_requirement_id, null: false
      t.bigint :compliance_requirements_control_id, null: false

      t.index :project_id, name: INDEX_PROJECT_ID
      t.index :namespace_id, name: INDEX_NAMESPACE_ID
      t.index :compliance_requirement_id, name: INDEX_COMPLIANCE_REQUIREMENT_ID
      t.index :compliance_requirements_control_id, name: INDEX_COMPLIANCE_REQUIREMENTS_CONTROL_ID
    end
  end
end
