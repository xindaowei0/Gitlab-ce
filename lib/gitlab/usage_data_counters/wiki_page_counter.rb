# frozen_string_literal: true

module Gitlab::UsageDataCounters
  class WikiPageCounter
    extend RedisCounter

    class << self
      def redis_key(event)
        "USAGE_WIKI_PAGES_#{event}".upcase
      end

      def method_missing(sym, *args)
        keys = %r/created|edited/
        msg = sym.to_s

        if args.none? && m = msg.match(%r/page_(#{keys})!/)
          increment(redis_key m[1])
        elsif args.none? && m = msg.match(%r/total_(#{keys})/)
          total_count(redis_key m[1])
        else
          super
        end
      end
    end
  end
end
