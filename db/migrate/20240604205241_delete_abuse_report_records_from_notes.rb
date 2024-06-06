# frozen_string_literal: true

class DeleteAbuseReportRecordsFromNotes < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.1'

  def up
    each_batch_range('notes', scope: ->(table) { table.all }, of: BATCH_SIZE) do |min, max|
      execute <<~SQL
        DELETE FROM notes
          WHERE notes.noteable_type = 'AbuseReport'
            and notes.namespace_id IS NULL
            AND notes.id BETWEEN #{min} AND #{max}
      SQL
    end
  end
end
