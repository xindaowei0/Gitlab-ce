# frozen_string_literal: true

class AddComplianceControlsEventsTable < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    create_table :compliance_controls_events do |t|
      t.text :reason, null: true, limit: 255
      t.integer :status, limit: 2, default: 0, null: false
      t.text :event_type, null: true, limit: 255
      t.bigint :event_id, null: true
      t.references :project, foreign_key: true, null: true, index: true

      t.timestamps_with_timezone null: false

      t.index [:event_type, :event_id]
    end
  end
end
