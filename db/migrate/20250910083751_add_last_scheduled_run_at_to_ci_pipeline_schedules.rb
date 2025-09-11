# frozen_string_literal: true

class AddLastScheduledRunAtToCiPipelineSchedules < Gitlab::Database::Migration[2.3]
  milestone '18.4'

  # rubocop:disable Migration/Datetime -- We are keeping it the same as next_run_at
  # which doesn't include the timezone.
  def change
    add_column :ci_pipeline_schedules, :last_scheduled_run_at, :datetime
  end
  # rubocop:enable Migration/Datetime
end
