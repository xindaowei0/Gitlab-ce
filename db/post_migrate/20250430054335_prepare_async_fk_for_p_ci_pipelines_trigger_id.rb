# frozen_string_literal: true

class PrepareAsyncFkForPCiPipelinesTriggerId < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers
  include Gitlab::Database::MigrationHelpers::WraparoundAutovacuum

  milestone '18.0'
  disable_ddl_transaction!

  SOURCE_TABLE_NAME = :p_ci_pipelines
  TARGET_TABLE_NAME = :ci_triggers
  COLUMN = :trigger_id
  TARGET_COLUMN = :id
  FK_NAME = :fk_rails_5022a2df47

  def up
    return unless can_execute_on?(:ci_pipelines)

    add_concurrent_partitioned_foreign_key(
      SOURCE_TABLE_NAME,
      TARGET_TABLE_NAME,
      name: FK_NAME,
      column: [COLUMN],
      target_column: [TARGET_COLUMN],
      on_update: :cascade,
      on_delete: :nullify,
      reverse_lock_order: true,
      validate: false
    )

    prepare_partitioned_async_foreign_key_validation(SOURCE_TABLE_NAME, name: FK_NAME)
  end

  def down
    return unless can_execute_on?(:ci_pipelines, :ci_pipeline_variables)

    unprepare_partitioned_async_foreign_key_validation(SOURCE_TABLE_NAME, name: FK_NAME)

    Gitlab::Database::PostgresPartitionedTable.each_partition(TABLE_NAME) do |partition|
      with_lock_retries do
        remove_foreign_key_if_exists(partition.identifier, name: FK_NAME)
      end
    end
  end
end
