# frozen_string_literal: true

class PartitionProjectDailyStatistics < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers::TableManagementHelpers

  milestone '18.4'

  DOWNTIME = false
  disable_ddl_transaction!

  def up
    partition_table_by_date 'project_daily_statistics', :date,
      min_date: 30.days.ago.beginning_of_month,
      max_date: 1.month.from_now
  end

  def down
    drop_partitioned_table_for 'project_daily_statistics'
  end
end
