# frozen_string_literal: true

module Ci
  module PipelineCreation
    module Inputs
      class ArrayInput < BaseInput
        extend ::Gitlab::Utils::Override

        def self.type_name
          'array'
        end

        override :validate_type
        def validate_type(value, default)
          return if value.is_a?(Array)

          error("#{default ? 'default' : 'provided'} value is not an array")
        end

        def actual_value(param)
          super.map do |item|
            if item.is_a?(Hash)
              item.stringify_keys
            else
              item
            end
          end
        end
      end
    end
  end
end
