# frozen_string_literal: true

# Interface to the Redis-backed cache store for keys that use a Redis set
module Gitlab
  module Repositories
    class AtomicSetCache
      attr_reader :repository, :namespace, :expires_in

      def initialize(repository, extra_namespace: nil, expires_in: 2.weeks)
        @repository = repository
        @namespace = repository.full_path.to_s
        @namespace += ":#{repository.project.id}" if repository.project
        @namespace = "#{@namespace}:#{extra_namespace}" if extra_namespace
        @expires_in = expires_in
      end

      def cache_key(type)
        "#{cache_namespace}:#{"#{type}:#{namespace}"}:set"
      end

      def write(key, value)
        # Use hash tags to ensure keys are in the same Redis Cluster slot
        full_key = cache_key_with_hash_tag(key)
        lock_key = "#{full_key}:lock"

        # Hash tags ({}) ensure that full_key and lock_key are assigned to the same
        # Redis Cluster slot, allowing multi-key operations in a clustered environment.
        # This addresses the CROSSSLOT error in Redis Cluster setups.

        script = <<~LUA
    local current_version = redis.call('get', KEYS[2]) or 0
    local new_version = current_version + 1
    redis.call('del', KEYS[1])
    redis.call('sadd', KEYS[1], unpack(ARGV, 1, #ARGV - 1))
    redis.call('set', KEYS[2], new_version)
    redis.call('expire', KEYS[1], ARGV[#ARGV])
    redis.call('expire', KEYS[2], ARGV[#ARGV])
    return new_version
        LUA

        with do |redis|
          redis.eval(script, keys: [full_key, lock_key], argv: value + [expires_in.to_i])
        end

        value
      end

      def fetch(key, &block)
        # Use hash tags to ensure keys are in the same Redis Cluster slot
        full_key = cache_key_with_hash_tag(key)
        lock_key = "#{full_key}:lock"

        # Hash tags ({}) ensure that full_key and lock_key are assigned to the same
        # Redis Cluster slot, allowing multi-key operations in a clustered environment.
        # This addresses the CROSSSLOT error in Redis Cluster setups.

        script = <<~LUA
    local members = redis.call('smembers', KEYS[1])
    local current_version = redis.call('get', KEYS[2])
    if #members > 0 and current_version then
      return {members, current_version}
    else
      local new_value = ARGV[1]
      local new_version = (current_version or 0) + 1
      redis.call('del', KEYS[1])
      redis.call('sadd', KEYS[1], unpack(cjson.decode(new_value)))
      redis.call('set', KEYS[2], new_version)
      redis.call('expire', KEYS[1], ARGV[2])
      redis.call('expire', KEYS[2], ARGV[2])
      return {cjson.decode(new_value), new_version}
    end
        LUA

        with do |redis|
          result = redis.eval(script, keys: [full_key, lock_key], argv: [block ? yield.to_json : '[]', expires_in.to_i])
          result[0]
        end
      end

      # Searches the cache set using SSCAN with the MATCH option. The MATCH
      # parameter is the pattern argument.
      # See https://redis.io/commands/scan#the-match-option for more information.
      # Returns an Enumerator that enumerates all SSCAN hits.
      def search(key, pattern)
        full_key = cache_key_with_hash_tag(key)

        with do |redis|
          exists = redis.exists?(full_key) # rubocop:disable CodeReuse/ActiveRecord -- false positive
          write(key, yield) unless exists

          redis.sscan_each(full_key, match: pattern)
        end
      end

      # copied from Gitlab::SetCache

      # Returns the number of keys deleted by Redis
      def expire(*keys)
        return 0 if keys.empty?

        with do |redis|
          keys_to_expire = keys.map { |key| cache_key("{#{key}}") }

          Gitlab::Instrumentation::RedisClusterValidator.allow_cross_slot_commands do
            if Gitlab::Redis::ClusterUtil.cluster?(redis)
              Gitlab::Redis::ClusterUtil.batch_unlink(keys_to_expire, redis)
            else
              redis.unlink(*keys_to_expire)
            end
          end
        end
      end

      def exist?(key)
        full_key = cache_key_with_hash_tag(key)
        with { |redis| redis.exists?(full_key) } # rubocop:disable CodeReuse/ActiveRecord -- false positive
      end

      def read(key)
        full_key = cache_key_with_hash_tag(key)
        with { |redis| redis.smembers(full_key) }
      end

      def include?(key, value)
        full_key = cache_key_with_hash_tag(key)
        with { |redis| redis.sismember(full_key, value) }
      end

      # Like include?, but also tells us if the cache was populated when it ran
      # by returning two booleans: [member_exists, set_exists]
      def try_include?(key, value)
        full_key = cache_key("{#{key}}")

        with do |redis|
          redis.multi do |multi|
            multi.sismember(full_key, value.to_s)
            multi.exists?(full_key) # rubocop:disable CodeReuse/ActiveRecord -- false positive
          end
        end
      end

      def ttl(key)
        with { |redis| redis.ttl(cache_key(key)) }
      end

      def count(key)
        with { |redis| redis.scard(cache_key(key)) }
      end

      private

      # See if it's possible to just replace the cache_key method with this.
      def cache_key_with_hash_tag(key)
        cache_key("{#{key}}")
      end

      def cache
        Gitlab::Redis::RepositoryCache
      end

      def cache_namespace
        Gitlab::Redis::Cache::CACHE_NAMESPACE
      end

      def with(&blk)
        cache.with(&blk) # rubocop:disable CodeReuse/ActiveRecord -- false positive
      end
    end
  end
end
