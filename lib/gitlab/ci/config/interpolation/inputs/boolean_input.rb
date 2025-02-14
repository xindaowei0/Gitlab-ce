# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Interpolation
        class Inputs
          class BooleanInput < BaseInput
            extend ::Gitlab::Utils::Override

            def self.type_name
              'boolean'
            end

            override :validate_type
            def validate_type(value, default)
              bool_value = Gitlab::Utils.to_boolean(value)
              return if [true, false].include?(bool_value)

              error("#{default ? 'default' : 'provided'} value is not a boolean")
            end
          end
        end
      end
    end
  end
end
