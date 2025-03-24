# frozen_string_literal: true

class CreateProjectComplianceViolations < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    create_table :project_compliance_violations do |t|
      t.bigint :project_id, null: false
      t.bigint :namespace_id, null: false
      t.bigint :compliance_requirements_control_id, null: false
      t.bigint :audit_event_id, null: true
      t.text :reason, null: true, limit: 255
      t.integer :status, limit: 2, default: 0, null: false

      t.index :project_id
      t.index :namespace_id
      t.index :compliance_requirements_control_id, name: 'index_compliance_violations_on_control_id'
      t.index :audit_event_id
      t.index :status

      t.timestamps_with_timezone null: false
    end
  end
end
