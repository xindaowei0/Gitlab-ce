# frozen_string_literal: true

class DropEpicMetricsTable < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def up
    drop_table :epic_metrics, if_exists: true
  end

  def down
    create_table :epic_metrics do |t|
      t.bigint :epic_id

      t.timestamps_with_timezone
    end
  end
end
