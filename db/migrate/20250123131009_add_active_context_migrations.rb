# frozen_string_literal: true

class AddActiveContextMigrations < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :ai_active_context_migrations, id: false do |t|
      t.text :version, primary_key: true, null: false, limit: 255
      t.integer :status, limit: 2, null: false, default: 0, index: true
      t.jsonb :metadata, null: false, default: {}

      t.datetime_with_timezone :started_at
      t.datetime_with_timezone :completed_at
      t.timestamps_with_timezone
    end
  end
end
