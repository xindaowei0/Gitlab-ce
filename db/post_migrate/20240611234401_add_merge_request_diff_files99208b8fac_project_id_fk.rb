# frozen_string_literal: true

class AddMergeRequestDiffFiles99208b8facProjectIdFk < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers

  milestone '17.2'
  disable_ddl_transaction!

  def up
    add_concurrent_partitioned_foreign_key(
      :merge_request_diff_files_99208b8fac,
      :projects,
      column: :project_id,
      on_delete: :cascade
    )
  end

  def down
    with_lock_retries do
      remove_foreign_key :merge_request_diff_files_99208b8fac, column: :project_id
    end
  end
end
