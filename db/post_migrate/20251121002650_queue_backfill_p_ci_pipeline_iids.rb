# frozen_string_literal: true

class QueueBackfillPCiPipelineIids < Gitlab::Database::Migration[2.3]
  milestone '18.7'

  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  MIGRATION = 'BackfillPCiPipelineIids'
  BATCH_SIZE = 10_000
  SUB_BATCH_SIZE = 1_000
  TABLE_NAME = :p_ci_pipelines

  def up
    each_partition do |partition, ids|
      next if empty_partition?(ids)

      queue_batched_background_migration(
        MIGRATION,
        partition.identifier,
        :id,
        :partition_id,
        ids,
        batch_size: BATCH_SIZE,
        sub_batch_size: SUB_BATCH_SIZE
      )
    end
  end

  def down
    each_partition do |partition, ids|
      delete_batched_background_migration(
        MIGRATION,
        partition.identifier,
        :id,
        [:partition_id, ids]
      )
    end
  end

  private

  def each_partition
    Gitlab::Database::PostgresPartitionedTable.each_partition(TABLE_NAME) do |partition|
      ids = partition.condition.scan(/\d+/).map(&:to_i)
      yield(partition, ids)
    end
  end

  def empty_partition?(ids)
    !connection.select_value(ActiveRecord::Base.sanitize_sql_array([<<~SQL, ids]))
      SELECT true FROM #{TABLE_NAME} WHERE partition_id IN (?) LIMIT 1;
    SQL
  end

  # Workaround to allow a single migration to enqueue multiple background migrations
  def assign_attributes_safely(migration, max_batch_size, batch_table_name, gitlab_schema, _queued_migration_version)
    super(migration, max_batch_size, batch_table_name, gitlab_schema, nil)
  end
end
