# frozen_string_literal: true

class CreateWorkItemCustomStatuses < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def change
    # Factory: /ee/spec/factories/work_items/statuses/custom/status.rb
    create_table :work_item_custom_statuses do |t| # rubocop:disable Migration/EnsureFactoryForTable -- reason above
      t.references :namespace, null: false, foreign_key: { on_delete: :cascade }
      t.text :name, null: false, limit: 255
      t.text :color, null: false, limit: 7
      t.datetime_with_timezone :updated_at, null: false
    end
  end
end
