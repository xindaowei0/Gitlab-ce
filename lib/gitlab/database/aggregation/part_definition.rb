# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      class PartDefinition
        attr_reader :name, :type, :expression, :description

        def initialize(name, type, expression = nil, description: nil, **)
          @name = name
          @type = type
          @expression = expression
          @description = description
        end

        def validate_part(_part)
          # no-op by default
        end

        def identifier
          raise NoMethodError
        end

        def instance_key(_context)
          identifier.to_s
        end
      end
    end
  end
end
