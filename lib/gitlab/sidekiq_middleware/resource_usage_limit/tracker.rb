# frozen_string_literal: true

# The Tracker class directly interface with Redis
module Gitlab
  module SidekiqMiddleware
    module ResourceUsageLimit
      class Tracker
        attr_reader :worker_name, :job, :worker, :limits

        def initialize(worker_class, worker_name, job)
          @worker = worker_class
          @worker_name = worker_name
          @job = job

          @limits = Gitlab::SidekiqLimits.limits_for(worker_name)
        end

        def track_usage
          exceeded = []
          tracking_response = update_tracking_keys

          tracking_response.each do |limit, resp|
            total = resp.first
            if total > limit.value
              track_exceeded_limit(worker_name, job, limit.name, limit.value)
              exceeded << limit
            end
          end

          exceeded
        end

        private

        def update_tracking_keys
          key_values_list = limits.filter_map do |l|
            duration = ::Gitlab::SafeRequestStore[l.key].to_f
            [l, duration] if duration != 0
          end

          response = with_redis do |c|
            c.pipelined do |p|
              key_values_list.map do |limit, duration|
                redis_key = limit_key(worker_name, limit.name, time_suffix(limit.window))
                p.incrbyfloat(redis_key, duration)
                p.expire(redis_key, limit.window)
              end
            end
          end

          key_values_list.map(&:first).zip(response.each_slice(2).to_a)
        end

        def time_suffix(window)
          Time.now.utc.to_i / window * window # round to the nearest window
        end

        # We add the time_suffix into the key name so that we only modify the key for the time window
        # of interest.
        # NOTE: `NX` is only supported for EXPIRE command from Redis 7.0.0.
        def limit_key(worker_name, limit_key, time_suffix)
          "resource_usage_limit:usage:{#{worker_name}}:#{limit_key}:#{time_suffix}"
        end

        def track_exceeded_limit(worker_name, job, key, limit)
          exceeded_limit_counter.increment({ worker: worker_name, limit_type: key })

          ::Gitlab::SidekiqLogging::ResourceUsageLimitLogger.instance.exceed_limit_log(job, key, limit)
        end

        def with_redis(&)
          ::Gitlab::Redis::RateLimiting.with(&) # rubocop:disable CodeReuse/ActiveRecord -- not AR
        end

        def exceeded_limit_counter
          @exceeded_limit_counter ||= ::Gitlab::Metrics.counter(:sidekiq_worker_limit_exceeded_total,
            'Count of completed jobs exceeding a worker limit')
        end
      end
    end
  end
end
