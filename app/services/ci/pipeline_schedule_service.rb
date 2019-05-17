# frozen_string_literal: true

module Ci
  class PipelineScheduleService < BaseService
    def execute(schedule)
      # Ensure next run at is set properly before creating a pipeline
      # otherwise, duplicate pipelines might be created.
      schedule.schedule_next_run!

      RunPipelineScheduleWorker.perform_async(schedule.id, schedule.owner.id)
    rescue => e
      error(schedule, e)
    end

    private

    def error(schedule, error)
      failed_creation_counter.increment

      Rails.logger.error "Failed to create a scheduled pipeline. " \
                         "schedule_id: #{schedule.id} message: #{error.message}"

      Gitlab::Sentry
        .track_exception(error,
                         issue_url: 'https://gitlab.com/gitlab-org/gitlab-ce/issues/41231',
                         extra: { schedule_id: schedule.id })
    end

    def failed_creation_counter
      @failed_creation_counter ||=
        Gitlab::Metrics.counter(:pipeline_schedule_creation_failed_total,
                                "Counter of failed attempts of pipeline schedule creation")
    end
  end
end
