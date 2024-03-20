# frozen_string_literal: true

module API
  module Entities
    module Ci
      class SuppressedHiddenVariable < Variable
        expose :value, documentation: { type: 'string', example: 'TEST_1' } do |variable, _options|
          variable.hidden? ? nil : variable.value
        end
      end
    end
  end
end
