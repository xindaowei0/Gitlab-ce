# frozen_string_literal: true

class SwapPartitionedWebHookLogs < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '18.0'

  TABLE_NAME = :web_hook_logs
  NEW_TABLE_NAME = :web_hook_logs_daily

  def up
    replace_with_partitioned_table(TABLE_NAME, NEW_TABLE_NAME)
  end

  def down
    rollback_replace_with_partitioned_table(TABLE_NAME, NEW_TABLE_NAME)
  end
end
