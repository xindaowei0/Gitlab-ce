# frozen_string_literal: true

class PrepareAsyncFkForPCiPipelinesTriggerId < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers
  include Gitlab::Database::MigrationHelpers::WraparoundAutovacuum

  milestone '18.0'
  disable_ddl_transaction!

  SOURCE_TABLE_NAME = :p_ci_pipelines
  TARGET_TABLE_NAME = :ci_triggers
  COLUMN = :trigger_id
  TARGET_COLUMN = :id
  FK_NAME = :fk_rails_69933909a9

  def up
    # NOTE: autovacuum is run on partitions
    # ideally we should include the gitlab_partitions_dynamic.partitions
    # but this partition is the one that take long time for now
    return unless can_execute_on?(:ci_pipelines)

    add_concurrent_partitioned_foreign_key(
      SOURCE_TABLE_NAME,
      TARGET_TABLE_NAME,
      column: COLUMN,
      target_column: TARGET_COLUMN,
      reverse_lock_order: true,
      on_update: :cascade,
      on_delete: :nullify,
      name: FK_NAME,
      validate: false
    )

    prepare_partitioned_async_foreign_key_validation(SOURCE_TABLE_NAME, name: FK_NAME)
  end

  def down
    # NOTE: autovacuum is run on partitions
    # ideally we should include the gitlab_partitions_dynamic.partitions
    # but this partition is the one that take long time for now
    return unless can_execute_on?(:ci_pipelines)

    unprepare_partitioned_async_foreign_key_validation(SOURCE_TABLE_NAME, name: FK_NAME)

    with_lock_retries do
      remove_foreign_key_if_exists(
        SOURCE_TABLE_NAME,
        TARGET_TABLE_NAME,
        name: FK_NAME,
        reverse_lock_order: true
      )
    end
  end
end
