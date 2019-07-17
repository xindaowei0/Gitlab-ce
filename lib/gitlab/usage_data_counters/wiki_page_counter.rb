# frozen_string_literal: true

module Gitlab::UsageDataCounters
  class WikiPageCounter
    extend RedisCounter

    class << self
      def page_created!
        increment(redis_page_created_key)
      end

      def total_created
        total_count(redis_page_created_key)
      end

      def redis_page_created_key
        'USAGE_WIKI_PAGES_CREATED'
      end
    end
  end
end
