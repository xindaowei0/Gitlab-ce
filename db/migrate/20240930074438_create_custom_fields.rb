# frozen_string_literal: true

class CreateCustomFields < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    create_table :custom_fields do |t| # rubocop:disable Migration/EnsureFactoryForTable -- factory is in `ee/spec/factories/issuables/custom_fields.rb`
      t.references :namespace, index: true, foreign_key: { on_delete: :cascade }, null: false
      t.timestamps_with_timezone null: false
      t.datetime_with_timezone :archived_at
      t.integer :field_type, null: false, limit: 2
      t.text :name, null: false, limit: 255
    end
  end
end
