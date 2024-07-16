# frozen_string_literal: true

class IndexEpicMetricsOnGroupId < Gitlab::Database::Migration[2.2]
  milestone '17.2'
  disable_ddl_transaction!

  INDEX_NAME = 'index_epic_metrics_on_group_id'

  def up
    add_concurrent_index :epic_metrics, :group_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :epic_metrics, INDEX_NAME
  end
end
