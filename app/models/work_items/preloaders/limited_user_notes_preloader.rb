# frozen_string_literal: true

module WorkItems
  module Preloaders
    class LimitedUserNotesPreloader
      NOTES_MAXIMUM_BYTES = 512.kilobytes

      def initialize(work_items)
        @work_items = work_items
      end

      def execute
        sql = <<~SQL
          WITH filtered_notes AS (
            SELECT *
            FROM notes
            WHERE noteable_id IN (?)
              AND noteable_type = 'Issue'
              AND system = false
          ),
          ranked_notes AS (
            SELECT
              fn.*,
              SUM(octet_length(note)) OVER (
                PARTITION BY noteable_id
                ORDER BY created_at DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
              ) as running_total_bytes
            FROM filtered_notes fn
          )
          SELECT *
          FROM ranked_notes
          WHERE running_total_bytes <= ?
          ORDER BY noteable_id, created_at DESC;
        SQL

        note_records = Note.find_by_sql([sql, work_items.select(:id), NOTES_MAXIMUM_BYTES])

        note_records_by_work_item = note_records.group_by(&:noteable_id)

        work_items.each do |work_item|
          work_item.association(:notes).target = note_records_by_work_item[work_item.id] || []
        end
      end

      private

      attr_reader :work_items
    end
  end
end
