# frozen_string_literal: true

class SwapPrimaryKeyForCiPipelinesToIncludePartitionId < Gitlab::Database::Migration[2.2]
  milestone '17.4'
  disable_ddl_transaction!

  TABLE_NAME = :ci_pipelines
  PRIMARY_KEY = :ci_pipelines_pkey
  OLD_INDEX_NAME = :index_ci_pipelines_on_id
  NEW_INDEX_NAME = :index_ci_pipelines_on_id_and_partition_id

  def up
    swap_primary_key(TABLE_NAME, PRIMARY_KEY, NEW_INDEX_NAME)
  end

  def down
    add_concurrent_index(TABLE_NAME, :id, unique: true, name: OLD_INDEX_NAME)
    add_concurrent_index(TABLE_NAME, [:id, :partition_id], unique: true, name: NEW_INDEX_NAME)

    unswap_primary_key(TABLE_NAME, PRIMARY_KEY, OLD_INDEX_NAME)
  end
end
