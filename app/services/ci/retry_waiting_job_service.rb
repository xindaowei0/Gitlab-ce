# frozen_string_literal: true

module Ci
  class RetryWaitingJobService
    attr_reader :build, :metrics

    def initialize(build, metrics = ::Gitlab::Ci::Queue::Metrics)
      @build = build
      @metrics = metrics
    end

    def execute
      return ServiceResponse.error(message: 'Job is not in waiting state') unless build_waiting?

      metrics.increment_queue_operation(:runner_queue_timeout)

      # Drop the current build and replace it with a new one
      build.drop(:runner_provisioning_timeout)

      return ServiceResponse.error(message: 'Job is not retryable') unless can_re_enqueue_build?

      # TODO: Check behavior with variables passed by user
      ::Ci::RetryJobService.new(build.project, build.user).execute(build)
    end

    private

    def build_waiting?
      build&.waiting_for_runner_ack?
    end

    def can_re_enqueue_build?
      build&.retryable?
    end
  end
end
