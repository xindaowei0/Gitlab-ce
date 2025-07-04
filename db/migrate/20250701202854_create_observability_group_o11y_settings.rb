# frozen_string_literal: true

class CreateObservabilityGroupO11ySettings < Gitlab::Database::Migration[2.3]
  milestone '18.2'

  def change
    create_table :observability_group_o11y_settings do |t|
      t.references :group, null: false, foreign_key: { to_table: :namespaces, on_delete: :cascade }, unique: true
      t.text :url, null: false, limit: 255
      t.text :email, null: false, limit: 255
      t.jsonb :password, null: false
      t.jsonb :secret_key, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
