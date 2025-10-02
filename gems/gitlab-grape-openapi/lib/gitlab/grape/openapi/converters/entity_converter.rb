# frozen_string_literal: true

module Gitlab
  module Grape
    module Openapi
      module Converters
        class EntityConverter
          attr_reader :entity_class, :schema_registry

          OBJECT_TYPE = 'object'
          ARRAY_TYPE = 'array'
          DEFAULT_TYPE = 'string'
          REF_KEY = '$ref'
          SCHEMA_PATH_PREFIX = '#/components/schemas/'

          def initialize(entity_class, schema_registry)
            @entity_class = entity_class
            @schema_registry = schema_registry
          end

          def convert
            schema = build_schema
            schema_registry.register(entity_class, schema)
            schema
          end

          private

          def build_schema
            Models::Schema.new.tap do |schema|
              schema.type = OBJECT_TYPE
              schema.properties = build_properties
            end
          end

          def build_properties
            root_exposures.each_with_object({}) do |exposure, properties|
              properties[exposure.attribute] = build_property(exposure)
            end
          end

          def build_property(exposure)
            property = extract_basic_attributes(exposure)

            merge_entity_reference!(property, exposure) if nested_entity?(exposure)

            property.compact
          end

          def extract_basic_attributes(exposure)
            documentation = exposure_documentation(exposure)
            options = exposure_options(exposure)

            {
              type: documentation[:type] || DEFAULT_TYPE,
              description: documentation[:desc],
              format: documentation[:format],
              default: options[:default],
              example: documentation[:example]
            }
          end

          def merge_entity_reference!(property, exposure)
            reference = build_reference(exposure)

            if array_exposure?(exposure)
              set_array_property!(property, reference)
            else
              set_reference_property!(property, reference)
            end
          end

          def set_array_property!(property, reference)
            property[:type] = ARRAY_TYPE
            property[:items] = { REF_KEY => reference }
          end

          def set_reference_property!(property, reference)
            property[:type] = nil
            property[REF_KEY] = reference
          end

          def build_reference(exposure)
            entity_name = nested_entity_class(exposure)
            "#{SCHEMA_PATH_PREFIX}#{entity_name}"
          end

          def root_exposures
            entity_class.root_exposure.nested_exposures
          end

          def exposure_documentation(exposure)
            exposure.documentation || {}
          end

          def exposure_options(exposure)
            exposure.send(:options) || {}
          end

          def nested_entity?(exposure)
            !nested_entity_class(exposure).nil?
          end

          def nested_entity_class(exposure)
            exposure_options(exposure)[:using]
          end

          def array_exposure?(exposure)
            exposure_documentation(exposure)[:is_array]
          end
        end
      end
    end
  end
end
