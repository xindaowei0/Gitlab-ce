# frozen_string_literal: true

class CreateProjectLimitsTable < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def up
    create_table :project_limits do |t|
      t.references :project, foreign_key: true, index: true, on_delete: :cascade, null: false
      t.bigint :max_number_of_vulnerabilities, null: false
    end
  end

  def down
    drop_table :project_limits
  end
end
