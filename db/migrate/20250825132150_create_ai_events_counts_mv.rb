# frozen_string_literal: true

class CreateAiEventsCountsMv < Gitlab::Database::Migration[2.3]
  milestone '18.4'

  def up
    execute <<~SQL
      CREATE MATERIALIZED VIEW IF NOT EXISTS  ai_events_counts_mv AS
      SELECT
          ROW_NUMBER() OVER () as id,
          date_trunc('day', timestamp)::date AS events_date,
          namespace_id,
          user_id,
          event,
          count(*) AS total_occurrences
      FROM ai_usage_events
      GROUP BY
          events_date,
          namespace_id,
          user_id,
          event
      WITH NO DATA
    SQL

    # rubocop:disable Migration/AddIndex -- No Downtime required, the table is empty
    add_index :ai_events_counts_mv,
      [:events_date, :event, :namespace_id, :user_id],
      unique: true,
      name: 'index_ai_events_counts_mv_uniq',
      include: [:total_occurrences]
    # rubocop:enable Migration/AddIndex
  end

  def down
    execute "DROP MATERIALIZED VIEW IF EXISTS ai_events_counts_mv;"
  end
end
