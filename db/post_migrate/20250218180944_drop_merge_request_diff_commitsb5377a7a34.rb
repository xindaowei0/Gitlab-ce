# frozen_string_literal: true

class DropMergeRequestDiffCommitsb5377a7a34 < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.10'
  disable_ddl_transaction!

  def up
    drop_partitioned_table_for('merge_request_diff_commits')
  end

  def down
    partition_table_by_int_range(
      'merge_request_diff_commits',
      'merge_request_diff_id',
      partition_size: 200_000_000,
      primary_key: %w[merge_request_diff_id relative_order]
    )

    add_column :merge_request_diff_commits_b5377a7a34, :project_id, :bigint
  end
end
