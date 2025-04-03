# frozen_string_literal: true

class CopyCodeSuggestionUsages < ClickHouse::Migration
  def up
    execute <<~SQL
      INSERT INTO code_suggestion_events
      (
          user_id,
          event,
          timestamp,
          namespace_path,
          unique_tracking_id,
          language,
          suggestion_size,
          branch_name
      )
      SELECT
          user_id,
          event,
          date_trunc('millisecond', timestamp) AS timestamp,
          namespace_path,
          unique_tracking_id,
          language,
          suggestion_size,
          branch_name
      FROM code_suggestion_usages
    SQL
  end

  def down
    # no-op
  end
end
