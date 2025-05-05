# frozen_string_literal: true

module Gitlab
  module Metrics
    module Samplers
      class ConcurrencyLimitSampler < BaseSampler
        include ExclusiveLeaseGuard

        DEFAULT_SAMPLING_INTERVAL_SECONDS = 30
        LEASE_TIMEOUT = 90

        def sample
          try_obtain_lease do
            while exclusive_lease.exists?
              report_metrics
              Kernel.sleep(DEFAULT_SAMPLING_INTERVAL_SECONDS)
            end

            reset_metrics
          end
        end

        private

        # Used by ExclusiveLeaseGuard
        def lease_timeout
          LEASE_TIMEOUT
        end

        def report_metrics
          # @logger.info("Running ConcurrencyLimitSampler pid #{Process.pid}")
          worker_maps.workers.each do |w|
            queue_size = concurrent_limit_service.queue_size(w.name)
            report_queue_size(w.name, queue_size) if queue_size > 0

            concurrent_worker_count = concurrent_limit_service.concurrent_worker_count(w.name)
            report_concurrent_workers(w.name, concurrent_worker_count) if concurrent_worker_count > 0
          end
        end

        def reset_metrics
          worker_maps.workers.each do |w|
            report_queue_size(w.name, 0)
            report_concurrent_workers(w.name, 0)
          end
        end

        def worker_maps
          Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkersMap
        end

        def concurrent_limit_service
          Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService
        end

        def report_queue_size(worker_name, queue_size)
          @queue_size_metric ||= Gitlab::Metrics.gauge(:sidekiq_concurrency_limit_queue_jobs,
            'Number of jobs queued by the concurrency limit middleware.')
          @queue_size_metric.set({ worker: worker_name }, queue_size)
        end

        def report_concurrent_workers(worker_name, concurrent_worker_count)
          @concurrency_metric ||= Gitlab::Metrics.gauge(:sidekiq_concurrency_limit_current_concurrent_jobs,
            'Current number of concurrent running jobs.')
          @concurrency_metric.set({ worker: worker_name }, concurrent_worker_count)
        end
      end
    end
  end
end
