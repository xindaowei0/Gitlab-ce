# frozen_string_literal: true

module Gitlab
  module UsageDataCounters
    class WebIdeMergeRequestsCounter
      extend RedisCounter

      def self.redis_counter_key
        'WEB_IDE_MERGE_REQUESTS_COUNT'
      end
    end
  end
end
