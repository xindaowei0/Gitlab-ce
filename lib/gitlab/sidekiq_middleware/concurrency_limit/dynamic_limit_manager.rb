# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module ConcurrencyLimit
      class DynamicLimitManager
        # TODO: Decide TTL
        TTL = 5.minutes
        attr_reader :worker_class, :worker_name

        def initialize(worker_name:, prefix:)
          @worker_name = worker_name
          @prefix = prefix
        end

        # Gets the current limit value in Redis.
        # Falls back on the max limit value set in WorkersMap if no limit is set in Redis.
        # Returns 0 if no limit is set.
        # @return [Integer] The current limit value, or 0 if no limit is set
        def current_limit
          value = with_redis do |r|
            value = r.get(current_limit_key)
            value.to_i if value
          end

          return value if value != 0 || !value.nil?

          max = limit_from_workers_map
          set_current_limit!(max)

          max
        end

        # Sets the current limit value in Redis
        # @param value [Integer] The new limit value to set
        def set_current_limit!(value)
          with_redis do |r|
            r.set(current_limit_key, value.to_i, ex: TTL)
          end
        end

        private

        def limit_from_workers_map
          WorkersMap.limit_for(worker: worker_name.safe_constantize)
        end

        def with_redis(&block)
          Redis::QueuesMetadata.with(&block) # rubocop:disable CodeReuse/ActiveRecord -- Not active record
        end

        def current_limit_key
          "#{@prefix}:{#{@worker_name.underscore}}:current_limit"
        end
      end
    end
  end
end
