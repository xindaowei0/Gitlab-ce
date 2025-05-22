# frozen_string_literal: true

class CreateLogTable < Gitlab::Database::Migration[2.3]
  TABLE_OPTIONS = {
    primary_key: %i[id date],
    options: 'PARTITION BY RANGE (date)'
  }.freeze

  disable_ddl_transaction!
  milestone '18.1'

  def change
    create_table :vulnerability_change_logs, **TABLE_OPTIONS do |t|
      t.timestamps_with_timezone null: false

      t.bigserial :id, null: false
      t.bigint :vulnerability_id, null: false
      t.date :date, null: false
      t.integer :project_id, null: false
      t.integer :status, null: false, default: 0, limit: 2
      t.integer :op, null: false, limit: 2

      t.index %i[status date id]
    end
  end
end
