# frozen_string_literal: true

class CreateNewCodeSuggestionDailyEvents < ClickHouse::Migration
  def up
    execute <<~SQL
      CREATE TABLE IF NOT EXISTS code_suggestion_daily_events_new
      (
          namespace_path DEFAULT '/',
          user_id UInt64 DEFAULT 0,
          date Date32 DEFAULT toDate(now64()),
          event UInt8 DEFAULT 0,
          language String DEFAULT '',
          occurrences UInt64 DEFAULT 0,
          suggestion_size UInt32 DEFAULT 0
      )
      ENGINE = SummingMergeTree
      PARTITION BY toYear(date)
      ORDER BY (namespace_path, date, user_id, event, language)
      SETTINGS index_granularity = 64;
    SQL
  end

  def down
    execute <<~SQL
      DROP VIEW IF EXISTS code_suggestion_daily_events_new
    SQL
  end
end
