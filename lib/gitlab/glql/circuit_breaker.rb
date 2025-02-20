# frozen_string_literal: true

module Gitlab
  module Glql
    class CircuitBreaker
      OPEN_STATE = "open"
      CLOSED_STATE = "closed"
      HALF_OPEN_STATE = "half_open"

      LOCK_DURATION = 15.minutes.to_i
      RETRY_LIMIT = 2
      TIMEOUT_KEY_PREFIX = "glql:query_circuit_breaker:"

      def initialize(query_string)
        @query_sha = Digest::SHA256.hexdigest(query_string.to_s)
        @redis_key = "#{TIMEOUT_KEY_PREFIX}#{@query_sha}"
      end

      def current_failures
        with_redis { |redis| redis.get(@redis_key).to_i }
      end

      def increment_failure
        with_redis { |redis| redis.incr(@redis_key) }
      end

      def lock_circuit
        with_redis { |redis| redis.expire(@redis_key, LOCK_DURATION) }
      end

      def state
        case current_failures
        when 0 then CLOSED_STATE
        when 1 then HALF_OPEN_STATE
        else OPEN_STATE
        end
      end

      def locked?
        state == OPEN_STATE
      end

      def half_open?
        state == HALF_OPEN_STATE
      end

      private

      def with_redis(&block)
        Gitlab::Redis::SharedState.with(&block) # rubocop: disable CodeReuse/ActiveRecord -- Disabling for proof of concept draft MR
      end
    end
  end
end
