# frozen_string_literal: true

class AddForeignKeyForCiRunnerMachinesRunnerId < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers

  milestone '18.3'

  disable_ddl_transaction!

  SOURCE_TABLE_NAME = :ci_runner_machines
  TARGET_TABLE_NAME = :ci_runners
  COLUMN = %i[runner_id runner_type]
  TARGET_COLUMN = %i[id runner_type]
  FK_NAME = :fk_rails_3f92913d28

  def up
    add_concurrent_partitioned_foreign_key(
      SOURCE_TABLE_NAME, TARGET_TABLE_NAME,
      name: FK_NAME,
      column: COLUMN,
      target_column: TARGET_COLUMN,
      validate: true,
      on_update: :cascade,
      on_delete: :cascade,
      reverse_lock_order: true
    )
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists(
        SOURCE_TABLE_NAME, TARGET_TABLE_NAME,
        name: FK_NAME, reverse_lock_order: true
      )
    end
  end
end
