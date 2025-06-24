# frozen_string_literal: true

module Gitlab
  module Redis
    class FeatureFlag < ::Gitlab::Redis::Wrapper
      FeatureFlagStore = Class.new(ActiveSupport::Cache::RedisCacheStore)

      class << self
        # The data we store on FeatureFlag is currently stored on Cache.
        def config_fallback
          Cache
        end

        def cache_store
          config = {
            redis: pool,
            pool: false,
            compress: Gitlab::Utils.to_boolean(ENV.fetch('ENABLE_REDIS_CACHE_COMPRESSION', '1')),
            namespace: Cache::CACHE_NAMESPACE,
            expires_in: 1.hour
          }

          if ActiveSupport::Cache.format_version == 6.1 # rubocop:disable Lint/FloatComparison -- only represented in float, other versions have very distinct float
            config[:coder] = ::Gitlab::Redis::Rails61CoderBackwardsCompatible
          end

          @cache_store ||= FeatureFlagStore.new(**config)
        end
      end
    end
  end
end
