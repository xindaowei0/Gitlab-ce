# frozen_string_literal: true

class AttachCustomLfkTriggerToCiPartitions < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers

  disable_ddl_transaction!

  milestone '17.8'

  PARTITIONED_TABLES = %w[p_ci_pipelines p_ci_builds]

  # Partitioned tables have old trigger names, before they were partitioned.
  OLD_TRIGGER_NAMES = {
    "p_ci_builds" => "ci_builds_loose_fk_trigger",
    "p_ci_pipelines" => "ci_pipelines_loose_fk_trigger"
  }

  def up
    PARTITIONED_TABLES.each do |partitioned_table|
      partitioned_table_identifier = "#{current_schema}.#{partitioned_table}"

      # Partitions
      Gitlab::Database::PostgresPartitionedTable.each_partition(partitioned_table) do |partition|
        with_lock_retries do
          untrack_record_deletions(partition.identifier)
          track_record_deletions_override_table_name(partition.name, partition.identifier, partition.parent_identifier)
        end
      end

      # Reattaching the new trigger function to the existing partitioned tables
      # but with an overridden table name
      with_lock_retries do
        untrack_record_deletions(partitioned_table, OLD_TRIGGER_NAMES[partitioned_table])
        track_record_deletions_override_table_name(partitioned_table, partitioned_table_identifier)
      end
    end
  end

  def down
    PARTITIONED_TABLES.each do |partitioned_table|
      # Partitions
      Gitlab::Database::PostgresPartitionedTable.each_partition(partitioned_table) do |partition|
        with_lock_retries do
          untrack_record_deletions(partition.identifier)

          if partition.schema == current_schema
            track_record_deletions(partition.name) # re-attach the old trigger
          end
        end
      end

      # Partitioned tables
      with_lock_retries do
        untrack_record_deletions(partitioned_table)
        track_record_deletions(partitioned_table, OLD_TRIGGER_NAMES[partitioned_table]) # re-attach the old trigger
      end
    end
  end
end
