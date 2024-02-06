# frozen_string_literal: true

class AddSynchronousFkValidationFromPCiBuildsPartitionsToCiStages < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '16.9'

  disable_ddl_transaction!

  COLUMNS = [:partition_id, :stage_id]
  SOURCE_TABLE_NAME = :p_ci_builds
  TARGET_TABLE_NAME = :ci_stages
  COLUMN = :stage_id
  TARGET_COLUMN = :id
  FK_NAME = :fk_3a9eaa254d_p
  PARTITION_COLUMN = :partition_id

  def up
    old_constraint = Gitlab::Database::PostgresForeignKey
                       .by_constrained_table_name(:p_ci_builds)
                       .by_referenced_table_name(:ci_stages)
                       .where.not(name: FK_NAME).first

    unless old_constraint&.valid?
      raise "Expected to find a valid foreign key between #{SOURCE_TABLE_NAME} and #{TARGET_TABLE_NAME}"
    end

    add_concurrent_partitioned_foreign_key(
      SOURCE_TABLE_NAME,
      TARGET_TABLE_NAME,
      column: [PARTITION_COLUMN, COLUMN],
      target_column: [PARTITION_COLUMN, TARGET_COLUMN],
      validate: false, # If set to true, it will create the FK on the routing table too
      reverse_lock_order: true,
      on_update: :cascade,
      on_delete: :cascade,
      name: FK_NAME
    )

    validate_partitioned_foreign_key(SOURCE_TABLE_NAME, COLUMNS, name: FK_NAME)
  end

  def down
    Gitlab::Database::PostgresPartitionedTable.each_partition(SOURCE_TABLE_NAME) do |partition|
      remove_foreign_key_if_exists(
        partition.identifier,
        TARGET_TABLE_NAME,
        name: FK_NAME,
        reverse_lock_order: true
      )
    end
  end
end
