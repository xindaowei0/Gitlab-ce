# frozen_string_literal: true

class AddMergeRequestDiffCommitsB5377a7a34ProjectIdFk < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers

  milestone '17.2'
  disable_ddl_transaction!

  def up
    add_concurrent_partitioned_foreign_key(
      :merge_request_diff_commits_b5377a7a34,
      :projects,
      column: :project_id,
      on_delete: :cascade
    )
  end

  def down
    with_lock_retries do
      remove_foreign_key :merge_request_diff_commits_b5377a7a34, column: :project_id
    end
  end
end
