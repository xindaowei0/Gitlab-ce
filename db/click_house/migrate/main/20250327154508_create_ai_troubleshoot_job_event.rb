# frozen_string_literal: true

class CreateAiTroubleshootJobEvent < ClickHouse::Migration
  def up
    execute <<-SQL
      CREATE TABLE ai_troubleshoot_job_events (
        id Int64,
        timestamp DateTime64(6, 'UTC') NOT NULL,
        user_id UInt64 NOT NULL,
        job_id UInt64 NOT NULL,
        project_id UInt64 NOT NULL,
        created_at DateTime64(6, 'UTC') NOT NULL DEFAULT now(),
        updated_at DateTime64(6, 'UTC') NOT NULL DEFAULT now(),
        event Int16 NOT NULL,
        namespace_path String,
        payload String,
        pipeline_id UInt64,
        merge_request_id UInt64,
        version DateTime64(6, 'UTC') DEFAULT NOW(),
        deleted Boolean DEFAULT false
      ) ENGINE=ReplacingMergeTree(version, deleted)
      PRIMARY KEY (id, timestamp)
      ORDER BY (id, timestamp)
      PARTITION BY toYYYYMM(timestamp)
    SQL

    execute <<-SQL
      CREATE TABLE ai_troubleshoot_job_daily_events (
        date Date,
        project_id UInt64,
        event Int16,
        pipeline_id UInt64 DEFAULT 0,
        merge_request_id UInt64 DEFAULT 0,
        events_count UInt64 DEFAULT 0,
        unique_users_count UInt64 DEFAULT 0,
        first_seen DateTime64(6, 'UTC'),
        last_seen DateTime64(6, 'UTC')
      ) ENGINE=SummingMergeTree()
      PARTITION BY toYYYYMM(date)
      ORDER BY (date, project_id, event, pipeline_id, merge_request_id)
      SETTINGS index_granularity = 64
    SQL

    execute <<-SQL
      CREATE MATERIALIZED VIEW IF NOT EXISTS ai_troubleshoot_job_events_mv
      TO ai_troubleshoot_job_daily_events
      AS
      SELECT
        toDate(timestamp) AS date,
        project_id,
        event,
        pipeline_id,
        merge_request_id,
        count() AS events_count,
        uniqExact(user_id) AS unique_users_count,
        min(timestamp) AS first_seen,
        max(timestamp) AS last_seen
      FROM ai_troubleshoot_job_events
      WHERE deleted = false
      GROUP BY date, project_id, event, pipeline_id, merge_request_id
    SQL
  end

  def down
    execute <<~SQL
      DROP VIEW IF EXISTS ai_troubleshoot_job_events_mv
    SQL

    execute <<-SQL
      DROP TABLE IF EXISTS ai_troubleshoot_job_daily_events
    SQL

    execute <<-SQL
      DROP TABLE IF EXISTS ai_troubleshoot_job_events
    SQL
  end
end
