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

        def track_quota_usage
          exceeded = false
          tracking_response = update_tracking_keys

          tracking_response.each_slice(2).with_index(0) do |tup, idx|
            key = limits_to_track[idx]
            total = tup.first

            limit_value = limits[key][:limit]

            if total > limit_value
              track_exceeded_limit(worker_name, job, key, limit_value)
              exceeded = true
            end
          end

          exceeded
        end

        private

        def update_tracking_keys
          key_values_list = limits_to_track.filter_map do |key|
            duration = ::Gitlab::SafeRequestStore[key].to_f
            [key, duration] if duration == 0
          end

          with_redis do |c|
            c.pipelined do |p|
              key_values_list.map do |key, duration|
                redis_key = limit_key(worker_name, key)
                p.incrbyfloat(redis_key, duration)
                p.expire(redis_key, limit_window(key), nx: true)
              end
            end
          end
        end

        def limits_to_track
          @limits_to_track ||= limits.keys
        end

        def limit_window(key)
          limits[key][:window]
        end

        def limit_key(worker_name, suffix)
          "resource_usage_limit:usage:{#{worker_name}}:#{suffix}"
        end

        def track_exceeded_limit(worker_name, job, key, limit)
          exceeded_limit_counter.increment({ worker: worker_name, limit_type: key })

          ::Gitlab::SidekiqLogging::ResourceUsageLimitLogger.instance.exceed_quota_log(job, key, limit)
        end

        def with_redis(&)
          ::Gitlab::Redis::RateLimiting.with(&) # rubocop:disable CodeReuse/ActiveRecord -- not AR
        end

        def exceeded_limit_counter
          @exceeded_limit_counter ||= ::Gitlab::Metrics.counter(:sidekiq_worker_quota_exceeded_total,
            'Count of completed jobs exceeding a worker limit')
        end
      end
    end
  end
end
