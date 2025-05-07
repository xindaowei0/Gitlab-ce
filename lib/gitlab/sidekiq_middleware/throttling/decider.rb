# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module Throttling
      class Decider
        Decision = Struct.new(:needs_throttle, :strategy)

        def initialize(worker_name)
          @worker_name = worker_name
        end

        # Returns Decision on how to throttle the worker
        #
        # @return Decision
        def execute
          # TODO: Add logging/metrics
          return Decision.new(true, Strategy::SoftThrottle) if spike_detected?

          return Decision.new(false, Strategy::None) unless db_duration_exceeded_quota?

          dominant_worker = get_pg_stat_activity_predominant_worker
          return Decision.new(true, Strategy::HardThrottle) if worker == dominant_worker

          Decision.new(true, Strategy::SoftThrottle)
        end

        private

        attr_reader :worker_name

        def db_duration_exceeded_quota?
          Gitlab::ResourceUsageLimiter.new(worker_name: worker_name).exceeded_limits?
        end

        def get_pg_stat_activity_predominant_worker
          Gitlab::Database::LoadBalancing.base_models.each do |bm|
            Gitlab::Database::StatActivity.new(db_connection_name(bm)).non_idle_connections_by_db(4)
          end
        end

        def spike_detected?
          # TODO: EWMA implementation
        end

        def db_connection_name(base_model)
          base_model.connection.load_balancer.name
        end
      end
    end
  end
end
