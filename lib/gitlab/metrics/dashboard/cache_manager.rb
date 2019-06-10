# frozen_string_literal: true

require 'set'

module Gitlab
  module Metrics
    module Dashboard
      class CacheManager
        CACHE_KEYS = 'all_cached_metrics_dashboards'

        class << self
          def register_key(key)
            new_keys = all_keys.add(key).join('|')

            Rails.cache.write(new_keys)
          end

          def unregister_key(key)
            all_keys.delete(key).join('|')

            Rails.cache.write(new_keys)
          end

          def all_keys
            Set.new(Rails.cache.read(CACHE_KEYS).split('|'))
          end
        end
      end
    end
  end
end
