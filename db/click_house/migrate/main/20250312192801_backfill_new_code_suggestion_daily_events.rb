# frozen_string_literal: true

class BackfillNewCodeSuggestionDailyEvents < ClickHouse::Migration
  def up
    execute <<~SQL
      INSERT INTO code_suggestion_daily_events_new
      (
          user_id,
          date,
          event,
          occurrences
      )
      SELECT
          user_id,
          date,
          event,
          occurrences
      FROM code_suggestion_daily_events;
    SQL
  end

  def down
    execute <<~SQL
      TRUNCATE TABLE code_suggestion_daily_events_new
    SQL
  end
end
