# frozen_string_literal: true

class CreateCodeSuggestionTables < ClickHouse::Migration
  def up
    execute <<~SQL
      CREATE TABLE IF NOT EXISTS code_suggestion_usages
      (
        user_id UInt64 DEFAULT 0,
        used_at DateTime64(6, 'UTC') DEFAULT now()
      ) ENGINE = ReplacingMergeTree
      PARTITION BY toYear(used_at)
      ORDER BY (user_id, used_at)
    SQL

    execute <<~SQL
      CREATE TABLE IF NOT EXISTS code_suggestion_daily_usages
      (
        user_id UInt64 DEFAULT 0,
        used_at Date DEFAULT toDate(now64()),
      ) ENGINE = ReplacingMergeTree
      PARTITION BY toYear(used_at)
      ORDER BY (user_id, used_at)
      SETTINGS index_granularity = 64
    SQL

    execute <<~SQL
      CREATE MATERIALIZED VIEW IF NOT EXISTS code_suggestion_daily_usages_mv
      TO code_suggestion_daily_usages
      AS
      SELECT
        user_id,
        used_at
      FROM code_suggestion_usages
      GROUP BY user_id, used_at
    SQL
  end

  def down
    execute <<~SQL
      DROP VIEW IF EXISTS code_suggestion_daily_usages_mv
    SQL

    execute <<~SQL
      DROP TABLE IF EXISTS code_suggestion_daily_usages
    SQL

    execute <<~SQL
      DROP TABLE IF EXISTS code_suggestion_usages
    SQL
  end
end
