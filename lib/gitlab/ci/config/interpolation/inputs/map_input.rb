# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Interpolation
        class Inputs
          class MapInput < BaseInput
            extend ::Gitlab::Utils::Override

            def self.type_name
              'map'
            end

            override :validate_type
            def validate_type(value, default)
              return if value.is_a?(Hash)

              error("#{default ? 'default' : 'provided'} value is not a map")
            end
          end
        end
      end
    end
  end
end
