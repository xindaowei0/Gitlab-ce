# frozen_string_literal: true

class WorkItemStatusTransitionMapping < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :work_item_status_transition_mappings do |t|
      t.bigint :namespace_id, null: false
      t.bigint :target_custom_status_id, null: true
      t.bigint :source_custom_status_id, null: true # maybe for later when we want to transition between lifecycles
      t.integer :source_system_defined_status_id, null: true, limit: 2

      t.timestamps_with_timezone null: false
    end
  end
end
