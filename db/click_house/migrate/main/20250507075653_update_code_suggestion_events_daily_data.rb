# frozen_string_literal: true

class UpdateCodeSuggestionEventsDailyData < ClickHouse::Migration
  def up
    execute("TRUNCATE TABLE code_suggestion_events_daily")

    execute(<<~SQL
      INSERT INTO code_suggestion_events_daily
      SELECT#{' '}
          namespace_path,#{' '}
          user_id,#{' '}
          toDate(timestamp) as date,#{' '}
          event,#{' '}
          language,#{' '}
          SUM(suggestion_size) as suggestions_size_sum,#{' '}
          COUNT(*) as occurrences#{' '}
      FROM code_suggestion_events#{' '}
      GROUP BY namespace_path, user_id, date, event, language
    SQL
           )
  end

  def down
    # no-op
  end
end
