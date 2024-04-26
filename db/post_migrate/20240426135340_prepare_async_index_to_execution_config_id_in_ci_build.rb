# frozen_string_literal: true

class PrepareAsyncIndexToExecutionConfigIdInCiBuild < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '17.0'

  INDEX_NAME = 'index_p_ci_builds_on_execution_config_id'
  COLUMNS = [:partition_id, :execution_config_id]

  def up
    prepare_async_index :p_ci_builds, COLUMNS, name: INDEX_NAME
  end

  def down
    unprepare_async_index(:p_ci_builds, COLUMNS, INDEX_NAME)
  end
end
