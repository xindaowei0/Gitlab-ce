# frozen_string_literal: true

module Gitlab
  module Redis
    class RepositoryCache < ::Gitlab::Redis::Wrapper
      # We create a subclass only for the purpose of differentiating between different stores in cache metrics
      RepositoryCacheStore = Class.new(ActiveSupport::Cache::RedisCacheStore)

      class << self
        # The data we store on RepositoryCache used to be stored on Cache.
        def config_fallback
          Cache
        end

        def cache_store
          config = {
            redis: pool,
            pool: false,
            compress: Gitlab::Utils.to_boolean(ENV.fetch('ENABLE_REDIS_CACHE_COMPRESSION', '1')),
            namespace: Cache::CACHE_NAMESPACE,
            expires_in: Cache.default_ttl_seconds
          }

          if ActiveSupport::Cache.format_version == 6.1 # rubocop:disable Lint/FloatComparison -- only represented in float, other versions have very distinct float
            config[:coder] = ::Gitlab::Redis::Rails61CoderBackwardsCompatible
          end

          @cache_store ||= RepositoryCacheStore.new(**config)
        end
      end
    end
  end
end
