# frozen_string_literal: true

class CreateCiRefspecsTable < ActiveRecord::Migration[5.0]
  include Gitlab::Database::MigrationHelpers

  DOWNTIME = false

  def change
    create_table :ci_pipeline_refspecs, id: :bigserial do |t|
      t.integer :pipeline_id, null: false
      t.string :refspec, null: false

      t.foreign_key :ci_pipelines, column: :pipeline_id, on_delete: :cascade
      t.index [:pipeline_id, :refspec], unique: true
    end
  end
end
