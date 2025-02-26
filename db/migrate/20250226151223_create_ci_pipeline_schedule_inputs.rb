# frozen_string_literal: true

class CreateCiPipelineScheduleInputs < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :ci_pipeline_schedule_inputs do |t|
      t.text :key, null: false, limit: 255
      t.binary :encrypted_value
      t.binary :encrypted_value_iv
      t.belongs_to :pipeline_schedule, foreign_key: { on_delete: :cascade, to_table: :ci_pipeline_schedules }
    end
  end
end
