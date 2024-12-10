# frozen_string_literal: true

class CreateSecurityPipelineExecutionSchedules < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  # rubocop:disable Migration/EnsureFactoryForTable -- Factory is security_pipeline_execution_policy_schedule
  def change
    create_table :security_pipeline_execution_schedules do |t|
      t.timestamps_with_timezone null: false
      t.datetime_with_timezone :next_run_at, null: false, index: true
      t.bigint :security_policy_id, null: false
      t.bigint :project_id, null: false
      t.text :cron, null: false, limit: 255
      t.text :timezone, limit: 128
    end
  end
  # rubocop:enable Migration/EnsureFactoryForTable
end
