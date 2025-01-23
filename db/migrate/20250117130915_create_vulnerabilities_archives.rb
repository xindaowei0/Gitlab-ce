# frozen_string_literal: true

class CreateVulnerabilitiesArchives < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  def change
    create_table :vulnerability_archives do |t|
      t.belongs_to :project, foreign_key: { on_delete: :cascade }, index: false
      t.date :date, null: false

      t.timestamps null: false

      t.index %i[project_id date]
    end
  end
end
