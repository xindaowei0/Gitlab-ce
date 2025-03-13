# frozen_string_literal: true

module Gitlab
  module Metrics
    module SliConfig
      def self.registered_classes
        @registered_classes ||= {}
      end

      def self.enabled_slis
        slis = SliConfig.registered_classes.filter_map { |_, fn| fn.call }
        sli_names = slis.map(&:to_s).join(', ')

        Gitlab::AppLogger.info "#{self} enabled SLIs: #{sli_names}, runtime=#{runtime}"
        slis
      end

      def self.register(klass, is_runtime_enabled_block)
        Gitlab::AppLogger.info "#{self} registering #{klass}, runtime=#{runtime}"

        SliConfig.registered_classes[klass.to_s] = -> do
          return unless is_runtime_enabled_block.call

          Gitlab::AppLogger.info "#{self}: enabling #{klass}, runtime=#{runtime}"
          klass
        end
      end

      def self.runtime
        return 'puma' if Gitlab::Runtime.puma?
        return 'sidekiq' if Gitlab::Runtime.sidekiq?

        'unknown'
      end

      module ConfigMethods
        def puma_enabled!(enable = true)
          is_runtime_enabled = -> { enable && Gitlab::Runtime.puma? }
          SliConfig.register(self, is_runtime_enabled)
        end

        def sidekiq_enabled!(enable = true)
          is_runtime_enabled = -> { enable && Gitlab::Runtime.sidekiq? }
          SliConfig.register(self, is_runtime_enabled)
        end
      end

      def self.included(base)
        base.extend(ConfigMethods)
      end
    end
  end
end
