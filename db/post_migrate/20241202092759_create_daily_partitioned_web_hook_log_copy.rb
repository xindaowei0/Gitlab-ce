# frozen_string_literal: true

class CreateDailyPartitionedWebHookLogCopy < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.7'
  disable_ddl_transaction!

  TABLE_NAME = 'web_hook_logs'
  PARTITION_COLUMN = 'created_at'

  def up
    partition_table_by_date(
      TABLE_NAME,
      PARTITION_COLUMN,
      min_date: Date.current.to_date,
      max_date: 1.month.from_now.to_date,
      strategy: :daily
    )
  end

  def down
    drop_partitioned_table_for(TABLE_NAME)
  end
end
