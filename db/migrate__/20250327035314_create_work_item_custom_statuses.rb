# frozen_string_literal: true

class CreateWorkItemCustomStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    create_table :work_item_custom_statuses do |t|
      t.references :namespace, null: false, foreign_key: { on_delete: :cascade }
      t.references :work_item_current_status, null: false, foreign_key: { to_table: :work_item_current_statuses,
                                                                          on_delete: :cascade }, index: { unique: true }
      t.text :name, null: false, limit: 255
      t.text :color, null: false, limit: 7
      t.datetime_with_timezone :updated_at, null: false
    end
  end
end
