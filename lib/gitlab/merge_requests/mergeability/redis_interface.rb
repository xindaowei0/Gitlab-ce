# frozen_string_literal: true
module Gitlab
  module MergeRequests
    module Mergeability
      class RedisInterface
        EXPIRATION = 6.hours
        VERSION = 1

        def save_check(merge_check:, result_hash:)
          with_redis do |redis|
            redis.set(merge_check.cache_key + ":#{VERSION}", result_hash.to_json, ex: EXPIRATION)
          end
        end

        def retrieve_check(merge_check:)
          with_redis do |redis|
            Gitlab::Json.parse(redis.get(merge_check.cache_key + ":#{VERSION}"), symbolize_keys: true)
          end
        end

        def with_redis(&block)
          Gitlab::Redis::Cache.with(&block) # rubocop:disable CodeReuse/ActiveRecord
        end

        def retrieve_pending_check(merge_check:)
          with_redis do |redis|
            redis.get(pending_cache_key(merge_check))
          end
        end

        def set_pending_check(merge_check:)
          with_redis do |redis|
            redis.set(pending_cache_key(merge_check), ex: 1.minute)
          end
        end

        def set_checked_check(merge_check:)
          with_redis do |redis|
            redis.del(pending_cache_key(merge_check))
          end
        end

        private

        def pending_cache_key(merge_check)
          "#{merge_check.cache_key}:#{VERSION}:pending"
        end
      end
    end
  end
end
