module GrapeOpenapiGenerator
  module Generators
    class Entity
      def initialize(entity_class, is_array: false)
        @entity_class = entity_class
        @is_array = is_array
      end

def to_h
  schema = {
    description: description
  }

  if @is_array
    schema[:type] = 'array'
    schema[:items] = {
      type: 'object',
      properties: entity_properties
    }
  else
    schema[:type] = 'object'
    schema[:properties] = entity_properties
  end

  schema
end

      private

      def entity_properties
        o = {}

        @entity_class.root_exposures.each do |exposure|
          puts "    Processing field #{exposure.attribute}"
          o[exposure.attribute] = {
            type: type(exposure),
          }

          if type(exposure) == 'object'
            # Sometimes using: is defined a String, but we don't know when.
            # Either use the passed class, or convert the string to the class.
            using_value = exposure.send(:options)[:using]
            klass = using_value.is_a?(String) ? Object.const_get(using_value) : using_value

            o[exposure.attribute][:properties] = Entity.new(klass).to_h[:properties]
          end
        end
        o
      end

      def type(exposure)
        if exposure.try(:subexposure)
          return 'object'
        end
        # Sometimes the type is defined as "object", which is a reserved work for OAPI.
        # We'll overwrite it as Hash for now.
        return 'hash' if exposure.documentation&.dig(:type) == 'object'

        exposure.documentation&.dig(:type) || 'string'
      end

      def description
        "#{ @entity_class&.name&.split('::')&.last&.underscore&.humanize } model"
      end
    end
  end
end
