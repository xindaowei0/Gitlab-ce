# frozen_string_literal: true

class CreateSecurityAttributes < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  def change
    create_table :security_attributes do |t|
      t.references :security_category, foreign_key: { on_delete: :cascade }, index: true, null: false
      t.timestamps_with_timezone null: false
      t.integer :editable_state, null: false, default: 0
      t.text :name, null: false, limit: 255
      t.text :description, default: nil, limit: 255
      t.text :color, null: false, limit: 10
    end
  end
end
