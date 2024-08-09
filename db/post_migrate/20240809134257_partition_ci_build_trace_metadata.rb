# frozen_string_literal: true

class PartitionCiBuildTraceMetadata < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  # rubocop:disable Migration/SchemaAdditionMethodsNoPost -- recreates the table in the same transaction
  def up
    drop_table(:ci_build_trace_metadata)

    create_table(:p_ci_build_trace_metadata, primary_key: [:build_id, :partition_id],
      options: 'PARTITION BY LIST (partition_id)', id: false, if_not_exists: true) do |t|
      t.bigint :build_id, null: false
      t.bigint :trace_artifact_id
      t.integer :archival_attempts, default: 0, null: false, limit: 2
      t.binary :checksum
      t.binary :remote_checksum
      t.datetime_with_timezone :last_archival_attempt_at
      t.datetime_with_timezone :archived_at
      t.bigint :partition_id, null: false

      t.index :trace_artifact_id
    end

    connection.execute(<<~SQL)
      CREATE TABLE IF NOT EXISTS ci_build_trace_metadata
        PARTITION OF p_ci_build_trace_metadata
        FOR VALUES IN (100, 101, 102);
    SQL
  end

  def down
    drop_table(:p_ci_build_trace_metadata)

    create_table(:ci_build_trace_metadata, id: false, if_not_exists: true) do |t|
      t.bigint :build_id, null: false
      t.bigint :trace_artifact_id
      t.integer :archival_attempts, default: 0, null: false, limit: 2
      t.binary :checksum
      t.binary :remote_checksum
      t.datetime_with_timezone :last_archival_attempt_at
      t.datetime_with_timezone :archived_at
      t.bigint :partition_id, null: false

      t.index :trace_artifact_id
    end
  end
  # rubocop:enable Migration/SchemaAdditionMethodsNoPost
end
