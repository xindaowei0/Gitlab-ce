# frozen_string_literal: true

class CreateAiUsageEventsTable < ClickHouse::Migration
  def up
    execute <<~SQL
      CREATE TABLE IF NOT EXISTS ai_usage_events
        (
          user_id UInt64 DEFAULT 0,
          event UInt16 DEFAULT 0,
          timestamp DateTime64(6, 'UTC') DEFAULT now64(),
          namespace_path String DEFAULT '0/',
          payload JSON DEFAULT '{}'
        ) ENGINE = ReplacingMergeTree
        PARTITION BY toYear(timestamp)
        ORDER BY (namespace_path, user_id, event, timestamp)
    SQL
  end

  def down
    execute <<~SQL
      DROP TABLE IF EXISTS ai_usage_events
    SQL
  end
end
