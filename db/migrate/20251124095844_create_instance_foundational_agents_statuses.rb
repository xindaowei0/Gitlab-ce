# frozen_string_literal: true

class CreateInstanceFoundationalAgentsStatuses < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  def up
    create_table :instance_foundational_agents_statuses do |t|
      t.references :ai_settings, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.text :reference, null: false, limit: 255
      t.boolean :enabled, null: false

      t.timestamps_with_timezone

      t.index [:ai_settings_id, :reference],
        unique: true,
        name: 'index_ifas_on_ai_settings_id_on_reference'
    end
  end

  def down
    drop_table :instance_foundational_agents_statuses
  end
end
