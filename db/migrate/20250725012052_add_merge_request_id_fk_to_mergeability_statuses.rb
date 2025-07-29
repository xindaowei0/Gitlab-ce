# frozen_string_literal: true

class AddMergeRequestIdFkToMergeabilityStatuses < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '18.3'

  TABLE_NAME = :merge_requests_mergeability_statuses

  def up
    add_concurrent_partitioned_foreign_key TABLE_NAME, :merge_requests, column: :merge_request_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key TABLE_NAME, column: :merge_request_id
    end
  end
end
