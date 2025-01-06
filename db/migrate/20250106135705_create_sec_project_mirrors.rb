# frozen_string_literal: true

class CreateSecProjectMirrors < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  TABLE_NAME = :sec_project_mirrors

  def change
    create_table TABLE_NAME do |t|
      t.integer :project_id, null: false, index: { unique: true }
      t.integer :namespace_id, null: false, index: true
    end
  end
end
