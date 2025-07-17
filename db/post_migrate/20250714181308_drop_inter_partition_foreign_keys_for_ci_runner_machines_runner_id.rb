# frozen_string_literal: true

class DropInterPartitionForeignKeysForCiRunnerMachinesRunnerId < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers

  milestone '18.3'

  disable_ddl_transaction!

  FK_NAME = :fk_rails_3f92913d27
  SOURCE_TABLE_NAME = :ci_runner_machines
  TARGET_TABLE_NAME = :ci_runners
  COLUMN = %i[runner_id runner_type]
  TARGET_COLUMN = %i[id runner_type]
  PARTITION_PREFIXES = %w[instance_type group_type project_type]

  def up
    PARTITION_PREFIXES.each do |partition|
      with_lock_retries do
        remove_foreign_key_if_exists(
          "#{partition}_#{SOURCE_TABLE_NAME}", "#{partition}_#{TARGET_TABLE_NAME}",
          name: FK_NAME, reverse_lock_order: true
        )
      end
    end
  end

  def down
    PARTITION_PREFIXES.each do |partition|
      add_concurrent_foreign_key(
        "#{partition}_#{SOURCE_TABLE_NAME}", "#{partition}_#{TARGET_TABLE_NAME}",
        name: FK_NAME,
        column: COLUMN,
        target_column: TARGET_COLUMN,
        validate: false,
        on_update: :cascade,
        on_delete: :cascade,
        reverse_lock_order: true
      )
    end
  end
end
