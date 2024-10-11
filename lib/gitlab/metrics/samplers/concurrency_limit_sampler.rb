# frozen_string_literal: true

module Gitlab
  module Metrics
    module Samplers
      class ConcurrencyLimitSampler < BaseSampler
        DEFAULT_SAMPLING_INTERVAL_SECONDS = 60

        def sample
          worker_maps.workers.each do |w|
            limit = worker_maps.limit_for(worker: w)
            queue_size = concurrent_limit_service.queue_size(w.name)
            current = concurrent_limit_service.concurrent_worker_count(w.name)

            report_prometheus_metrics(w, queue_size, limit, current)
          end
        end

        private

        def worker_maps
          Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkersMap
        end

        def concurrent_limit_service
          Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService
        end

        def report_prometheus_metrics(worker, queue_size, limit, currently_executing)
          @queue_size_metric ||= Gitlab::Metrics.gauge(:sidekiq_concurrency_limit_queue_jobs,
            'Number of jobs queued by the concurrency limit middleware.',
            {},
            :max)
          @queue_size_metric.set({ worker: worker.name }, queue_size)

          @limit_metric ||= Gitlab::Metrics.gauge(:sidekiq_concurrency_limit_max_concurrent_jobs,
            'Max number of concurrent running jobs.',
            {})
          @limit_metric.set({ worker: worker.name }, limit)

          @concurrency_metric ||= Gitlab::Metrics.gauge(:sidekiq_concurrency_limit_current_concurrent_jobs,
            'Current number of concurrent running jobs.',
            {})
          @concurrency_metric.set({ worker: worker.name }, currently_executing)
        end
      end
    end
  end
end
