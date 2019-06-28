# frozen_string_literal: true.

module Gitlab
  module Peek
    module RedisInstrumented
      def call(*args, &block)
        start = Time.now
        super(*args, &block)
      ensure
        duration = (Time.now - start)
        add_call_details(duration, args)
      end

      private

      def add_call_details(duration, args)
        # redis-rb passes an array (e.g. [:get, key])
        return unless args.length == 1

        redis_args = args.first

        return unless redis_args.length >= 2

        data = {
          cmd: "#{redis_args.first} #{redis_args.second}",
          duration: duration,
          backtrace: Gitlab::Profiler.clean_backtrace(caller)
        }

        detail_store << data
      end

      def detail_store
        ::Gitlab::SafeRequestStore['redis_call_details'] ||= []
      end
    end
  end
end

module Peek
  module Views
    module RedisDetailed
      def results
        super.merge(details: details)
      end

      def details
        detail_store
          .sort { |a, b| b[:duration] <=> a[:duration] }
          .map(&method(:format_call_details))
      end

      def detail_store
        ::Gitlab::SafeRequestStore['redis_call_details'] ||= []
      end

      def format_call_details(call)
        call.merge(duration: (call[:duration] * 1000).round(3))
      end
    end
  end
end

class Redis::Client
  prepend Gitlab::Peek::RedisInstrumented
end

class Peek::Views::Redis
  prepend Peek::Views::RedisDetailed
end
