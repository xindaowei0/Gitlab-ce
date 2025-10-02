# frozen_string_literal: true

module Gitlab
  module Grape
    module Openapi
      class SchemaRegistry
        attr_reader :schemas

        def initialize
          @schemas = {}
        end

        def register(entity_class, schema)
          @schemas[entity_class] = schema if schema.is_a?(::Gitlab::Grape::Openapi::Models::Schema)
        end
      end
    end
  end
end
