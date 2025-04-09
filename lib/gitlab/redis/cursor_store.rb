# frozen_string_literal: true

module Gitlab
  module Redis
    class CursorStore
      def initialize(namespace, ttl: 1.hour)
        @namespace = namespace
        @ttl = ttl.to_i
      end

      def commit(payload)
        Gitlab::Redis::SharedState.with do |redis|
          redis.hset(namespace, payload, ex: ttl)
        end
      end

      def cursor
        Gitlab::Redis::SharedState.with do |redis|
          redis.hgetall(namespace)
        end.except('ex')
      end

      private

      attr_reader :namespace, :ttl
    end
  end
end
