# frozen_string_literal: true

class RemoveEpicIdFromEpicMetrics < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  disable_ddl_transaction!

  def up
    with_lock_retries do
      remove_foreign_key :epic_metrics, column: :epic_id
    end
  end

  def down
    add_concurrent_foreign_key :epic_metrics, :epics, column: :epic_id, on_delete: :cascade
  end
end
