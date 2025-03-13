# frozen_string_literal: true

module Gitlab
  module Usage
    module Metrics
      module Instrumentations
        class IntegrationsInheritingProjectsActiveMetric < DatabaseMetric
          operation :count

          def initialize(metric_definition)
            super

            type = options[:type]

            return if type.in?(allowed_types)

            raise ArgumentError, "type #{type} must be one of: #{allowed_types.join(', ')}"
          end

          relation do |options|
            type = Integration.integration_name_to_type(options[:type])

            Integration.active.where.not(project: nil).where.not(inherit_from_id: nil).where(type: type)
          end

          private

          def allowed_types
            Integration.available_integration_names(include_dev: false, include_disabled: true)
          end
        end
      end
    end
  end
end
