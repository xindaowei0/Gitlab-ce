# frozen_string_literal: true

class CreateWorkItemCustomStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    # Factory: /ee/spec/factories/work_items/statuses/custom/status.rb
    create_table :work_item_custom_statuses do |t| # rubocop:disable Migration/EnsureFactoryForTable -- reason above
      t.references :namespace, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.timestamps_with_timezone null: false
      t.integer :category, null: false, default: 0, limit: 2
      t.text :name, null: false, limit: 255
      t.text :color, null: false, limit: 7

      t.index [:namespace_id, :name], unique: true
    end
  end
end
