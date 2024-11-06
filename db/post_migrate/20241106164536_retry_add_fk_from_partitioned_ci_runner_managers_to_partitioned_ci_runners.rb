# frozen_string_literal: true

class RetryAddFkFromPartitionedCiRunnerManagersToPartitionedCiRunners < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '17.7'

  disable_ddl_transaction!

  SOURCE_TABLE_NAME = :ci_runner_machines_687967fa8a
  TARGET_TABLE_NAME = :ci_runners_e59bb2812d
  COLUMN = %i[runner_id runner_type]
  TARGET_COLUMN = %i[id runner_type]
  FK_NAME = :fk_rails_3f92913d27

  def up
    add_concurrent_partitioned_foreign_key(SOURCE_TABLE_NAME, TARGET_TABLE_NAME,
      name: FK_NAME,
      column: COLUMN,
      target_column: TARGET_COLUMN,
      validate: true,
      on_update: :cascade,
      on_delete: :cascade,
      reverse_lock_order: true)
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists(SOURCE_TABLE_NAME, TARGET_TABLE_NAME, name: FK_NAME, reverse_lock_order: true)
    end
  end
end
