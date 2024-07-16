# frozen_string_literal: true

class IndexRequestDiffFiles9908b8facOnProjectId < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '17.2'

  INDEX_NAME = 'index_merge_request_diff_files_99208b8fac_on_project_id'

  def up
    add_concurrent_partitioned_index(
      :merge_request_diff_files_99208b8fac,
      :project_id,
      name: INDEX_NAME
    )
  end

  def down
    remove_concurrent_partitioned_index_by_name :merge_request_diff_files_99208b8fac, INDEX_NAME
  end
end
