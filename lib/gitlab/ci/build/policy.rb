# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      module Policy
        def self.fabricate(specs)
          specifications = specs.to_h.map { |spec, value|
            const_get(spec.to_s.camelize).new(value)
          }

          specifications.compact
        end
      end
    end
  end
end
