# frozen_string_literal: true

# The Tracker class directly interface with Redis
module Gitlab
  module SidekiqMiddleware
    module ResourceUsageLimit
      class Throttler
        attr_reader :worker

        def initialize(worker, type)
          @worker = worker
          @type = type
        end

        def execute
          # NOTE: for now we report only stats
          throttle_counter.increment({ worker: worker_name, throttle_type: type })
          ::Gitlab::SidekiqLogging::ResourceUsageLimitLogger.instance.throttling_worker(worker_name, type)
        end

        private

        def throttle_counter
          @throttle_counter ||= ::Gitlab::Metrics.counter(:sidekiq_worker_throttled_total,
            'Count of throttling attempts for a Sidekiq worker')
        end
      end
    end
  end
end
