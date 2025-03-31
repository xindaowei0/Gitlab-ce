# frozen_string_literal: true

class CreateWorkItemCustomLifecycleStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    # Factory: /ee/spec/factories/work_items/statuses/custom/lifecycle_status.rb
    create_table :work_item_custom_lifecycle_statuses do |t| # rubocop:disable Migration/EnsureFactoryForTable -- reason above
      t.references :namespace, null: false, foreign_key: { on_delete: :cascade }
      t.bigint :work_item_custom_lifecycle_id, null: false
      t.bigint :work_item_custom_status_id, null: false
      t.integer :position, null: false

      t.timestamps_with_timezone null: false
    end

    add_index :work_item_custom_lifecycle_statuses, :work_item_custom_status_id,
      name: 'idx_wi_custom_lifecycle_statuses_on_status_id'

    # Add a unique index to ensure a status can only appear once in a lifecycle
    add_index :work_item_custom_lifecycle_statuses,
      [:work_item_custom_lifecycle_id, :work_item_custom_status_id],
      unique: true,
      name: 'idx_wi_custom_lifecycle_statuses_on_lifecycle_and_status'

    # Add an index for efficient ordering by position within a lifecycle
    add_index :work_item_custom_lifecycle_statuses,
      [:work_item_custom_lifecycle_id, :position],
      name: 'idx_wi_custom_lifecycle_statuses_on_lifecycle_and_position'
  end
end
