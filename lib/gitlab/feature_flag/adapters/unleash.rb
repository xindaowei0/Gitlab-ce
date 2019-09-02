# frozen_string_literal: true

module Gitlab
  module FeatureFlag
    module Adapters
      class Unleash
        class Feature
          def enable(key, thing = true)
            # TODO:
          end
      
          def disable(key, thing = false)
            # TODO:
          end
      
          def enable_group(key, group)
            # Not Implemented yet
          end
      
          def disable_group(key, group)
            # Not Implemented yet
          end

          def remove
            # TODO:
          end

          # new(Unleash::ToggleFetcher.toggle_cache[key])
        end

        class << self
          def available?
            Gitlab.config.unleash.enabled
          end

          def all
            Unleash::ToggleFetcher.toggle_cache
          end

          def get(key)
            Feature.get(key)
          end

          def enabled?(key, thing = nil, default_enabled: false)
            feature = get(key)

            # If we're not default enabling the flag or the feature has been set, always evaluate.
            # `persisted?` can potentially generate DB queries and also checks for inclusion
            # in an array of feature names (177 at last count), possibly reducing performance by half.
            # So we only perform the `persisted` check if `default_enabled: true`
            !default_enabled || persisted?(feature) ? feature.enabled?(thing) : true
          end

          def remove(key)
            get(key).remove
          end

          def configure
            ::Unleash.configure do |config|
              config.url            = Gitlab.config.unleash.url
              config.app_name       = Gitlab.config.unleash.app_name
              config.instance_id    = Gitlab.config.unleash.instance_id
              config.logger         = Logger.new(STDOUT)    # TODO: Structured logging
              config.log_level      = Logger::DEBUG
            end
          end

          private

          def context
            context = Unleash::Context.new
            context.user_id = 123
          end
        end
      end
    end
  end
end
