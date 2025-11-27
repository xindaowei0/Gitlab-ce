# frozen_string_literal: true

class CreateInstanceFoundationalAgentsStatuses < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  disable_ddl_transaction!

  def up
    create_table :instance_foundational_agents_statuses, id: false, primary_key: [:ai_settings_id, :reference] do |t|
      t.references :ai_settings, foreign_key: { on_delete: :cascade }
      t.text :reference, null: false, limit: 255
      t.boolean :enabled, null: false

      t.timestamps_with_timezone
    end
  end

  def down
    drop_table :instance_foundational_agents_statuses
  end
end
