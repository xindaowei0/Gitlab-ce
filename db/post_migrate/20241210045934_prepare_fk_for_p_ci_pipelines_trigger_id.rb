# frozen_string_literal: true

class PrepareFkForPCiPipelinesTriggerId < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.8'
  disable_ddl_transaction!

  SOURCE = :p_ci_pipelines
  TARGET = :ci_triggers
  COLUMN = :trigger_id
  TARGET_COLUMN = :id
  FK_NAME = :fk_rails_5022a2df47

  def up
    add_concurrent_partitioned_foreign_key(
      SOURCE, TARGET,
      column: [COLUMN],
      target_column: [TARGET_COLUMN],
      name: FK_NAME,
      on_delete: :nullify,
      validate: false,
      reverse_lock_order: true
    )

    prepare_partitioned_async_foreign_key_validation(
      SOURCE, [COLUMN], name: FK_NAME
    )
  end

  def down
    Gitlab::Database::PostgresPartitionedTable.each_partition(SOURCE) do |partition|
      with_lock_retries do
        remove_foreign_key_if_exists(
          partition.identifier, TARGET,
          name: FK_NAME,
          reverse_lock_order: true
        )
      end
    end
  end
end
