# frozen_string_literal: true

class CreateNamespaceFoundationalAgentsStatuses < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  disable_ddl_transaction!

  def up
    create_table :namespace_foundational_agents_statuses,
      id: false,
      primary_key: [:namespace_ai_setting_id, :reference] do |t|
      t.references :namespace_ai_setting,
        null: false,
        index: { name: 'idx_ns_agents_status_on_ns_ai_setting' },
        foreign_key: { primary_key: :namespace_id, on_delete: :cascade, to_table: :namespace_ai_settings }
      t.text :reference, null: false, limit: 255
      t.boolean :enabled, null: false

      t.timestamps_with_timezone null: false
    end
  end

  def down
    drop_table :namespace_foundational_agents_statuses
  end
end
