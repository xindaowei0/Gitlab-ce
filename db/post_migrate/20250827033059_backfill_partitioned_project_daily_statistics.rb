# frozen_string_literal: true

class BackfillPartitionedProjectDailyStatistics < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '18.4'
  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main_org

  DOWNTIME = false

  def up
    enqueue_partitioning_data_migration 'project_daily_statistics'
  end

  def down
    cleanup_partitioning_data_migration 'project_daily_statistics'
  end
end
