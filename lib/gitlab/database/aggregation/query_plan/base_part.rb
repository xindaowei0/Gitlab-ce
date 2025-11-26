# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      class QueryPlan
        class BasePart
          include ActiveModel::Validations

          attr_reader :definition, :configuration

          delegate :name, to: :definition

          validate -> { definition.validate_part(self) }

          def initialize(definition, configuration)
            @definition = definition
            @configuration = configuration
          end

          def instance_key
            definition.instance_key(configuration)
          end
        end
      end
    end
  end
end
