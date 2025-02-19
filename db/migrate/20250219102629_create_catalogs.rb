# frozen_string_literal: true

class CreateCatalogs < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :catalogs do |t|
      t.timestamps_with_timezone null: false
      t.jsonb :data, default: {}, null: false
    end
  end
end
