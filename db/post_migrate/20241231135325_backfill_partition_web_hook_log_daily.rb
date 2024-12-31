# frozen_string_literal: true

class BackfillPartitionWebHookLogDaily < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.8'
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    enqueue_partitioning_data_migration(:web_hook_logs, p_table_name: :web_hook_logs_daily)
  end

  def down
    cleanup_partitioning_data_migration(:web_hook_logs, :web_hook_logs_daily)
  end
end
