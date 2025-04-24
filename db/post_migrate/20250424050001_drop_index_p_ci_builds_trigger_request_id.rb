# frozen_string_literal: true

class DropIndexPCiBuildsTriggerRequestId < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::IndexHelpers
  include Gitlab::Database::MigrationHelpers::WraparoundAutovacuum

  milestone '18.0'
  disable_ddl_transaction!

  TABLE = :p_ci_builds
  COLUMN = :trigger_request_id
  INDEX_NAME = :tmp_p_ci_builds_trigger_request_id_idx
  WHERE = 'trigger_request_id IS NOT NULL'

  def up
    # NOTE: autovacuum is run on partitions
    # ideally we should include the gitlab_partitions_dynamic.partitions
    # but this partition is the one that take long time for now
    return unless can_execute_on?(:ci_builds)

    remove_concurrent_partitioned_index_by_name(TABLE, INDEX_NAME)
  end

  def down
    # NOTE: autovacuum is run on partitions
    # ideally we should include the gitlab_partitions_dynamic.partitions
    # but this partition is the one that take long time for now
    return unless can_execute_on?(:ci_builds)

    add_concurrent_partitioned_index(TABLE, COLUMN, name: INDEX_NAME, where: WHERE)
  end
end
