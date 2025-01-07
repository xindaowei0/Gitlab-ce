# frozen_string_literal: true

module Ci
  class PipelineScheduleService < BaseService
    include Services::ReturnServiceResponses

    def execute(schedule)
      return error("Failed to schedule pipeline.", :error) unless project.persisted?

      # Ensure `next_run_at` is set properly before creating a pipeline.
      # Otherwise, multiple pipelines could be created in a short interval.
      schedule.schedule_next_run!
      RunPipelineScheduleWorker.perform_async(schedule.id, current_user&.id)
    end
  end
end
