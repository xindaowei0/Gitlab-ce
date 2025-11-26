# frozen_string_literal: true

module Gitlab
  module Logging
    module FieldStandard
      CONFIG_PATH = File.expand_path('field_standard_config.yml', __dir__)

      def self.inject!
        ::Labkit::Logging::JsonLogger.prepend Checker
      end

      def self.allow_list
        @allow_list ||= (
          config.fetch('allow_list', []) +
          config.fetch('ignore', []) +
          config.fetch('todo', [])
        ).freeze
      end

      def self.config
        @config ||= (YAML.safe_load(File.read(CONFIG_PATH)) || []).freeze
      end

      def self.once(fields)
        @seen ||= Set.new

        key = fields.sort

        return unless @seen.add?(key)

        @seen.add(key)
        yield
      end

      module Checker
        def format_message(...)
          json = super

          fields = Gitlab::Json.parse(json).keys

          unknown_fields = fields - ::Gitlab::Logging::FieldStandard.allow_list

          if unknown_fields.any?
            Gitlab::Logging::FieldStandard.once(unknown_fields) do
              Kernel.warn "Logger #{self.class.name || '<Anonymous>'} emitted unknown fields: #{unknown_fields.inspect}"
            end
          end

          json
        end
      end
    end
  end
end
