# frozen_string_literal: true

class CreateWorkItemCustomLifecycleStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    # Factory: /ee/spec/factories/work_items/statuses/custom/lifecycle_status.rb
    create_table :work_item_custom_lifecycle_statuses do |t| # rubocop:disable Migration/EnsureFactoryForTable -- reason above
      t.references :namespace, null: false, foreign_key: { on_delete: :cascade }
      t.bigint :lifecycle_id, null: false
      t.bigint :status_id, null: false
      t.integer :position, null: false, default: 0
      t.timestamps_with_timezone null: false
    end
  end
end
