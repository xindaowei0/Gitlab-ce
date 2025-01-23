# frozen_string_literal: true

class CreateVulnerabilitiesArchivedRecords < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :vulnerability_archived_records do |t|
      t.belongs_to :project, foreign_key: { on_delete: :cascade }, null: false
      t.belongs_to :archive, foreign_key: { on_delete: :cascade, to_table: :vulnerability_archives }, null: false
      t.bigint :vulnerability_id, null: false, index: { unique: true }

      t.jsonb :data, null: false

      t.timestamps null: false
    end
  end
end
