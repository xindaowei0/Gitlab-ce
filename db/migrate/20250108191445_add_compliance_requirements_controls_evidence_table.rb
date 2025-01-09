# frozen_string_literal: true

class AddComplianceRequirementsControlsEvidenceTable < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    create_table :compliance_requirements_controls_evidence do |t|
      t.references :compliance_requirements_control, foreign_key: true, null: false,
        index: { name: 'index_compliance_evidence_on_control_id' }
      t.references :compliance_controls_event, foreign_key: true, null: false,
        index: { name: 'index_compliance_evidence_on_event_id' }

      t.timestamps_with_timezone null: false
    end
  end
end
