# frozen_string_literal: true

# Interface to the Redis-backed cache store for keys that use a Redis set
module Gitlab
  class RepositorySetCache < Gitlab::SetCache
    attr_reader :repository, :namespace, :expires_in

    def initialize(repository, extra_namespace: nil, expires_in: 2.weeks)
      @repository = repository
      @namespace = repository.full_path.to_s
      @namespace += ":#{repository.project.id}" if repository.project
      @namespace = "#{@namespace}:#{extra_namespace}" if extra_namespace
      @expires_in = expires_in
    end

    def cache_key(type)
      super("#{type}:#{namespace}")
    end

    def write(key, value)
      full_key = cache_key(key)
      lock_key = "#{full_key}:lock"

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
      full_key = cache_key(key)
      lock_key = "#{full_key}:lock"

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
        result = redis.eval(script, keys: [full_key, lock_key],
          argv: [block ? yield.to_json : '[]', expires_in.to_i])
        result[0]
      end
    end

    # Searches the cache set using SSCAN with the MATCH option. The MATCH
    # parameter is the pattern argument.
    # See https://redis.io/commands/scan#the-match-option for more information.
    # Returns an Enumerator that enumerates all SSCAN hits.
    def search(key, pattern, &block)
      full_key = cache_key(key)

      with do |redis|
        exists = redis.exists?(full_key) # rubocop:disable CodeReuse/ActiveRecord
        write(key, yield) unless exists

        redis.sscan_each(full_key, match: pattern)
      end
    end

    private

    def cache
      Gitlab::Redis::RepositoryCache
    end

    def with(&blk)
      cache.with(&blk) # rubocop:disable CodeReuse/ActiveRecord
    end
  end
end
