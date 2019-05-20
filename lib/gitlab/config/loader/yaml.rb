# frozen_string_literal: true

module Gitlab
  module Config
    module Loader
      class Yaml
        def initialize(config)
          @config = YAML.safe_load(config, [Symbol], [], true)
          @deep_size = Gitlab::DeepSize.new(@config)
        rescue Psych::Exception => e
          raise Loader::FormatError, e.message
        end

        def valid?
          is_h? && !too_big?
        end

        def load!
          raise Loader::FormatError, 'The parsed YAML is too big' if too_big?
          raise Loader::FormatError, 'Invalid configuration format' unless is_h?

          @config.deep_symbolize_keys
        end

        private

        def is_h?
          @config.is_a?(Hash)
        end

        def too_big?
          !@deep_size.valid?
        end
      end
    end
  end
end
