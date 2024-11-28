# frozen_string_literal: true

class AddPrepareIndexForPCiPipelinesTriggerId < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.7'
  TABLE = :p_ci_pipelines
  COLUMN = :trigger_id
  INDEX_NAME = :index_p_ci_pipelines_on_trigger_id

  def up
    prepare_partitioned_async_index(TABLE, COLUMN, name: INDEX_NAME)
  end

  def down
    unprepare_partitioned_async_index(TABLE, COLUMN, name: INDEX_NAME)
  end
end
