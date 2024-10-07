# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module ResourceUsageLimit
      class Middleware
        include ::Gitlab::SidekiqMiddleware::WorkerContext

        def initialize(worker, job)
          @worker = worker
          @job = job
          @worker_name = name_from_class(worker, job)
        end

        def perform
          yield
          exceeded_limits = Tracker.new(worker.class, worker_name, job).track_usage
          return if exceeded_limits.empty?

          throttle(exceeded_limits)
        end

        attr_reader :job, :worker, :worker_name

        private

        def throttle(exceeded_limits)
          suspected_workers = fetch_dominant_active_count_worker(exceeded_limits)

          if suspected_workers.include?(worker_name)
            Throttler.new(worker_name, :hard).execute
          else
            Throttler.new(worker_name, :soft).execute
            suspected_workers.each { |w| Throttler.new(w, :soft).execute }
          end
        end

        def fetch_dominant_active_count_workers(limits)
          limits.flat_map do |l|
            next unless l.metadata[:db_config_name]

            # TODO: lookup sampler cached details
            # to be implemented in a separate MR.
            []
          end
        end

        def name_from_class(worker_class, job)
          worker = find_worker(worker_class, job)
          worker.try(:name) || worker.class.name
        end
      end
    end
  end
end
