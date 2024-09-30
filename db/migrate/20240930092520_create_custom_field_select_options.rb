# frozen_string_literal: true

class CreateCustomFieldSelectOptions < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    create_table :custom_field_select_options do |t| # rubocop:disable Migration/EnsureFactoryForTable -- factory is in `ee/spec/factories/issuables/custom_field_select_options.rb`
      t.references :namespace, index: true, foreign_key: { on_delete: :cascade }, null: false
      t.bigint :custom_field_id, null: false
      t.timestamps_with_timezone null: false
      t.text :value, null: false, limit: 255

      t.index :custom_field_id
    end
  end
end
