# frozen_string_literal: true

class CreateComplianceRequirementsControls < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  INDEX_NAMESPACE_ID = 'idx_compliance_requirements_controls_on_namespace_id'
  INDEX_COMPLIANCE_REQUIREMENT_ID = 'idx_compliance_requirements_controls_on_requirement_id'
  UNIQUE_INDEX_NAME_REQUIREMENT_ID = 'uniq_compliance_requirements_controls_name_requirement_id'

  def change
    create_table :compliance_requirements_controls do |t|
      t.timestamps_with_timezone null: false

      t.integer :name, limit: 2, null: false
      t.integer :control_type, limit: 2, null: false
      t.text :external_url
      t.text :expression
      t.bigint :namespace_id, null: false
      t.bigint :compliance_requirement_id, null: false

      t.index :namespace_id, name: INDEX_NAMESPACE_ID
      t.index :compliance_requirement_id, name: INDEX_COMPLIANCE_REQUIREMENT_ID
      t.index [:name, :compliance_requirement_id], name: UNIQUE_INDEX_NAME_REQUIREMENT_ID
    end
  end
end
