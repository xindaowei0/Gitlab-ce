# frozen_string_literal: true

class CreateWorkItemCurrentStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    create_table :work_item_current_statuses do |t|
      t.references :work_item, null: false, foreign_key: { to_table: :issues }, index: { unique: true }
      t.bigint :system_defined_status_id, null: false
      t.datetime_with_timezone :changed_to_status_at, null: false

      t.index [:system_defined_status_id], name: 'idx_work_item_statuses_on_system_defined_status'
    end
  end
end
