# frozen_string_literal: true

module Search
  module Cache
    DEFAULT_EXPIRES_IN = 1.minute

    def yield_with_cache(resource, action, expires_in: DEFAULT_EXPIRES_IN)
      cache_key = cache_key(resource, action)

      Gitlab::Redis::Cache.with do |redis|
        value = redis.get(cache_key)

        if value.nil?
          value = yield
          serialized_value = serialize(value)
          redis.set(cache_key, serialized_value, ex: expires_in)
        else
          value = deserialize(value)
        end

        value
      end
    end

    private

    def cache_key(resource, action)
      "search_#{resource.class.name.downcase}_#{resource.id}_#{action}"
    end

    def serialize(value)
      if value.is_a?(Array)
        Gitlab::Json.generate({ type: 'array', data: value })
      else
        Gitlab::Json.generate({ type: 'scalar', data: value })
      end
    end

    def deserialize(value)
      Gitlab::Json.parse(value)['data']
    end
  end
end
