# frozen_string_literal: true

class AddForeignKeyToCiBuildsToExecutionConfigs < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers

  disable_ddl_transaction!

  milestone '17.0'

  SOURCE_TABLE_NAME = :p_ci_builds
  TARGET_TABLE_NAME = :p_ci_builds_execution_configs
  COLUMN = [:partition_id, :execution_config_id]
  TARGET_COLUMN = [:partition_id, :id]
  FK_NAME = :fk_rails_25dc49c011

  def up
    add_concurrent_partitioned_foreign_key(
      SOURCE_TABLE_NAME, TARGET_TABLE_NAME,
      column: COLUMN,
      target_column: TARGET_COLUMN,
      on_update: :cascade,
      on_delete: :nullify,
      validate: false,
      reverse_lock_order: true,
      name: FK_NAME
    )

    prepare_partitioned_async_foreign_key_validation(
      SOURCE_TABLE_NAME, COLUMN,
      name: FK_NAME
    )
  end

  def down
    unprepare_partitioned_async_foreign_key_validation(
      SOURCE_TABLE_NAME, COLUMN,
      name: FK_NAME
    )

    Gitlab::Database::PostgresPartitionedTable.each_partition(SOURCE_TABLE_NAME) do |partition|
      with_lock_retries do
        remove_foreign_key_if_exists(
          partition.identifier, TARGET_TABLE_NAME,
          name: FK_NAME,
          reverse_lock_order: true
        )
      end
    end

    with_lock_retries do
      remove_foreign_key_if_exists(SOURCE_TABLE_NAME,
        TARGET_TABLE_NAME,
        name: FK_NAME,
        reverse_lock_order: true
      )
    end
  end
end
