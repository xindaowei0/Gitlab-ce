# frozen_string_literal: true

class DropIndexCiPipelinesOnProjectIdAndShaAndId < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '18.1'
  disable_ddl_transaction!

  TABLE_NAME = :p_ci_pipelines
  INDEX_NAME = :ci_pipelines_on_project_id_and_sha_and_id
  COLUMN_NAMES = [:project_id, :sha, :id]

  def up
    remove_concurrent_partitioned_index_by_name(TABLE_NAME, name: INDEX_NAME)
  end

  def down
    add_concurrent_partitioned_index(TABLE_NAME, TABLE_NAME, name: INDEX_NAME)
  end
end
