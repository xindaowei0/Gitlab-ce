# frozen_string_literal: true

module Gitlab
  module UsageDataCounters
    class WebIdeCounter
      extend RedisCounter

      class << self
        def increment_commits_count
          increment(redis_commits_key)
        end

        def total_commits_count
          total_count(redis_commits_key)
        end

        def increment_merge_requests_count
          increment(redis_merge_requests_key)
        end

        def total_merge_requests_count
          total_count(redis_merge_requests_key)
        end

        def increment_views_count
          increment(redis_views_key)
        end

        def total_views_count
          total_count(redis_views_key)
        end

        def redis_commits_key
          'WEB_IDE_COMMITS_COUNT'
        end

        def redis_merge_requests_key
          'WEB_IDE_MERGE_REQUESTS_COUNT'
        end

        def redis_views_key
          'WEB_IDE_VIEWS_COUNT'
        end
      end
    end
  end
end
