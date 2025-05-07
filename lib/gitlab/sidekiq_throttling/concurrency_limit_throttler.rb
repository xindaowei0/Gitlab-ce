# frozen_string_literal: true

module Gitlab
  module SidekiqThrottling
    class ConcurrencyLimitThrottler
      include ExclusiveLeaseGuard

      def initialize
        @alive = true
      end

      def call
        while @alive
          sleep(1.minute)

          try_obtain_lease do
            workers.each do |worker|
              decision = throttling_decision(worker)

              next unless decision.needs_throttle

              throttle!(worker, strategy)
            end
          end

          stop
        end
      end

      def stop
        @alive = false
      end

      def lease_timeout
        1.minute
      end

      private

      def throttling_decision(worker)
        Gitlab::SidekiqMiddleware::Throttling::Decider.new(worker.name).execute
      end

      def throttle!(worker, strategy)
        current_limit = concurrency_limit_service.current_limit(worker)
        new_limit = strategy.call(current_limit)

        # TODO: Add logging/metrics
        set_current_limit!(worker, limit: new_limit)
      end

      def current_limit(worker)
        concurrency_limit_service.current_limit(worker)
      end

      def set_current_limit!(worker, limit:)
        concurrency_limit_service.set_current_limit!(worker, limit: limit)
      end

      def strategies
        Gitlab::SidekiqMiddleware::Throttling::Strategy
      end

      def workers
        Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkersMap.workers
      end

      def concurrency_limit_service
        Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService
      end
    end
  end
end
