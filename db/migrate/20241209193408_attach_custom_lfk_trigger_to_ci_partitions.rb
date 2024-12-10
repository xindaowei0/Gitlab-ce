# frozen_string_literal: true

class AttachCustomLfkTriggerToCiPartitions < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::LooseForeignKeyHelpers

  milestone '17.7'

  PARTITIONED_TABLES = %w[p_ci_pipelines p_ci_builds]

  class PostgresPartition < Gitlab::Database::SharedModel
    scope :for_parent_table, ->(parent_table) do
      if Gitlab::Database::FULLY_QUALIFIED_IDENTIFIER.match?(parent_table)
        where(parent_identifier: parent_table).order(:name)
      else
        where("parent_identifier = concat(current_schema(), '.', ?)", parent_table).order(:name)
      end
    end
  end

  def up
    Gitlab::Database::SharedModel.using_connection(connection) do
      PARTITIONED_TABLES.each do |partitioned_table|
        partitions = PostgresPartition.for_parent_table(partitioned_table)
        partitions.each do |partition|
          untrack_record_deletions(partition.identifier)
          track_record_deletions_on_partition(partition.name, partition.identifier, partition.parent_identifier)
        end
      end
    end
  end

  def down
    # Reverting to the old state, where the old triggers were only
    # added on the partitions that were on the `current_schema`
    Gitlab::Database::SharedModel.using_connection(connection) do
      PARTITIONED_TABLES.each do |partitioned_table|
        partitions = PostgresPartition.for_parent_table(partitioned_table)
        partitions.each do |partition|
          untrack_record_deletions(partition.identifier)

          if partition.schema == current_schema
            track_record_deletions(partition.name) # re-attach the old trigger
          end
        end
      end
    end
  end
end
