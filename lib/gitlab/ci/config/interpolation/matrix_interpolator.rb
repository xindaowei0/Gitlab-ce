# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Interpolation
        ##
        # Performs matrix variable interpolation in needs:parallel:matrix configurations.
        # This interpolator specifically handles the `$[[ matrix.VARIABLE_NAME ]]` syntax
        # to enable dynamic job dependencies based on matrix values.
        #
        class MatrixInterpolator
          MATRIX_EXPRESSION_REGEXP = Gitlab::UntrustedRegexp.new('(\$\[\[\s*matrix\.(\w+)\s*\]\])')

          def initialize(matrix_variables)
            @matrix_variables = matrix_variables || {}
          end

          def interpolate(needs_config)
            interpolate_value(needs_config)
          end

          private

          attr_reader :matrix_variables

          def interpolate_value(value)
            case value
            when String
              interpolate_string(value)
            when Hash
              value.transform_values { |v| interpolate_value(v) }
            when Array
              value.map { |v| interpolate_value(v) }
            else
              value
            end
          end

          def interpolate_string(value)
            matches = MATRIX_EXPRESSION_REGEXP.scan(value)

            return value if matches.empty?

            matches.reduce(value) do |result, match|
              full_match = match[0] # The full $[[ matrix.VAR ]] expression
              var_name = match[1]   # Just the variable name
              replacement = matrix_variables[var_name].to_s

              result.gsub(full_match, replacement)
            end
          end
        end
      end
    end
  end
end
