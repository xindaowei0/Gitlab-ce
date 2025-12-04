# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      class PartDefinition
        attr_reader :name, :type, :expression, :secondary_expression, :description

        def initialize(name, type, expression = nil, description: nil, **)
          @name = name
          @type = type
          @expression = expression
          @description = description
        end

        def identifier
          name
        end

        def instance_key(_context)
          identifier.to_s
        end
      end
    end
  end
end
