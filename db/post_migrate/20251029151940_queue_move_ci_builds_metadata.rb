# frozen_string_literal: true

class QueueMoveCiBuildsMetadata < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  MIGRATION = 'MoveCiBuildsMetadata'
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 100

  def up
    return unless Gitlab.com_except_jh?

    Gitlab::Database::PostgresPartitionedTable.each_partition(:p_ci_builds_metadata) do |partition|
      partition_ids = partition.condition.scan(/\d+/).map(&:to_i)
      next if empty_partition?(partition_ids)

      queue_batched_background_migration(
        MIGRATION,
        :p_ci_builds_metadata,
        :id,
        :partition_id,
        partition_ids,
        batch_size: BATCH_SIZE,
        sub_batch_size: SUB_BATCH_SIZE,
        batch_min_value: batch_min_value(partition_ids),
        batch_max_value: batch_max_value(partition_ids)
      )
    end
  end

  def down
    return unless Gitlab.com_except_jh?

    Gitlab::Database::PostgresPartitionedTable.each_partition(:p_ci_builds_metadata) do |partition|
      partition_ids = partition.condition.scan(/\d+/).map(&:to_i)

      delete_batched_background_migration(
        MIGRATION,
        :p_ci_builds_metadata,
        :id,
        [:partition_id, partition_ids]
      )
    end
  end

  private

  def batch_min_value(ids)
    connection.select_value(ActiveRecord::Base.sanitize_sql_array([<<~SQL, ids]))
      SELECT MIN(id) FROM p_ci_builds_metadata WHERE partition_id IN (?);
    SQL
  end

  def batch_max_value(ids)
    connection.select_value(ActiveRecord::Base.sanitize_sql_array([<<~SQL, ids]))
      SELECT MAX(id) FROM p_ci_builds_metadata WHERE partition_id IN (?);
    SQL
  end

  def empty_partition?(ids)
    !connection.select_value(ActiveRecord::Base.sanitize_sql_array([<<~SQL, ids]))
      SELECT true FROM p_ci_builds_metadata WHERE partition_id IN (?) LIMIT 1;
    SQL
  end

  # Workaround to allow a single migration to enqueue multiple background migrations
  def assign_attributes_safely(migration, max_batch_size, batch_table_name, gitlab_schema, _queued_migration_version)
    super(migration, max_batch_size, batch_table_name, gitlab_schema, nil)
  end
end
