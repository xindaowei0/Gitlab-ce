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
          exceeded = Tracker.new(worker.class, worker_name, job).track_quota_usage
          Throttler.new(worker_name).throttle if exceeded
        end

        private

        attr_reader :job, :worker, :worker_name

        def name_from_class(worker_class, job)
          worker = find_worker(worker_class, job)
          worker.try(:name) || worker.class.name
        end
      end
    end
  end
end
