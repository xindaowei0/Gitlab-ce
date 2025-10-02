module Gitlab
  module Grape
    module Openapi
      module Models
        class Schema
          attr_accessor :properties, :type

          # Schema is only defined for entity schema at the moment. Grape entity doesn't support
          # things like allOf, maxItems, etc.
          # Parameter schema will require these, once we get to that point.
          # Perhaps as a subclass.

          def initialize
            @properties = {}
          end

          def method_missing(method_name, *args, &block)
            properties[method_name] if properties.key?(method_name)
          end

          def respond_to_missing?(method_name, include_private = false)
            properties.key?(method_name) || super
          end

          def to_h
            build_schema_hash
          end

          private

          def build_schema_hash
            {}.tap do |hash|
              add_type_and_format(hash)
              add_metadata(hash)
              add_properties(hash)
            end
          end

          def add_type_and_format(hash)
            hash[:type] = type if type
            hash[:format] = @properties[:format] if @properties[:format]
          end

          def add_metadata(hash)
            hash[:description] = description if description
            hash[:default] = default if default
            hash[:example] = example if example
          end

          def add_properties(hash)
            return if properties.empty?

            hash[:properties] = properties.transform_values(&:to_h)
          end

          def description
            @properties[:description]
          end

          def default
            @properties[:default]
          end

          def example
            @properties[:example]
          end
        end
      end
    end
  end
end
