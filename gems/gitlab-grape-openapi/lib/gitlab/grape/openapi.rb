# frozen_string_literal: true

require_relative "openapi/version"
require_relative "openapi/configuration"
require_relative "openapi/generator"
require_relative "openapi/schema_registry"

# Converters
require_relative "openapi/converters/entity_converter"

# Models
require_relative "openapi/models/schema"

module Gitlab
  module Grape
    module Openapi
      class << self
        attr_writer :configuration

        def configuration
          @configuration ||= Configuration.new
        end

        def configure
          yield(configuration)
        end

        def generate(api_classes, options = {})
          Generator.new(api_classes, options).generate
        end
      end
    end
  end
end
