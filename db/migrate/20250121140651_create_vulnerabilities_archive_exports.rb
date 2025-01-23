# frozen_string_literal: true

class CreateVulnerabilitiesArchiveExports < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :vulnerability_archive_exports do |t|
      t.references :project, null: false, foreign_key: { on_delete: :cascade }
      t.daterange :date_range, null: false
      t.integer :file_store
      t.text :file, limit: 255

      t.timestamps null: false
    end
  end
end
