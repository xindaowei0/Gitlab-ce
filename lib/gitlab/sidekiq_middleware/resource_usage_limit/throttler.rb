# frozen_string_literal: true

# The Tracker class directly interface with Redis
module Gitlab
  module SidekiqMiddleware
    module ResourceUsageLimit
      class Throttler
        attr_reader :worker

        def initialize(worker)
          @worker = worker
        end

        def throttle
          # check for any worker that takes up a large majority of non-idle counts
          # in the pg_stat_activity table. That worker is suspected to be causing
          # the worker to bust the limit.
          #
          # NOTE: this assumes that the limit is tracking a database-related resource.
          suspected_worker = fetch_dominant_active_count_worker

          if worker == suspected_worker
            report(worker, type: :hard)
          else
            report(worker, type: :soft)
            report(suspected_worker, type: :soft) if suspected_worker
          end
        end

        private

        def fetch_dominant_active_count_worker
          # TODO: lookup sampler cached details
          # to be implemented in a separate MR.
          nil
        end

        def report(worker_name, type:)
          throttle_counter.increment({ worker: worker_name, throttle_type: type })
          ::Gitlab::SidekiqLogging::ResourceUsageLimitLogger.instance.throttling_worker(worker_name, type)
        end

        def throttle_counter
          @throttle_counter ||= ::Gitlab::Metrics.counter(:sidekiq_worker_quota_exceeded_total,
            'Count of throttling attempts for a Sidekiq worker')
        end
      end
    end
  end
end
