# frozen_string_literal: true

class AddInputsToCiPipelineSchedules < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    add_column :ci_pipeline_schedules, :inputs, :jsonb, default: {}, null: false
  end
end
