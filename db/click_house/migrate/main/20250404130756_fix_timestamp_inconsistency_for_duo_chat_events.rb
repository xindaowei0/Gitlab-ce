# frozen_string_literal: true

class FixTimestampInconsistencyForDuoChatEvents < ClickHouse::Migration
  def up
    execute <<~SQL
      CREATE TABLE IF NOT EXISTS duo_chat_events_backup
      (
        user_id UInt64 DEFAULT 0,
        event UInt8 DEFAULT 0,
        namespace_path String DEFAULT '0/',
        timestamp DateTime64(6, 'UTC') DEFAULT now64()
      ) ENGINE = ReplacingMergeTree
      PARTITION BY toYear(timestamp)
      ORDER BY (user_id, event, timestamp)
    SQL

    execute <<~SQL
      EXCHANGE TABLES duo_chat_events_backup AND duo_chat_events
    SQL

    execute <<~SQL
      INSERT INTO duo_chat_events
      (
          user_id,
          event,
          namespace_path,
          timestamp
      )
      SELECT
          user_id,
          event,
          namespace_path,
          date_trunc('millisecond', timestamp) AS timestamp
      FROM duo_chat_events_backup
    SQL
  end

  def down
    # swap back and remove backup
    execute <<~SQL
      EXCHANGE TABLES duo_chat_events_backup AND duo_chat_events
    SQL

    execute <<~SQL
      DROP TABLE IF EXISTS duo_chat_events_backup
    SQL
  end
end
