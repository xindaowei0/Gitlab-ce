# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Interpolation
        class Inputs
          def initialize(specs, args)
            @spec_inputs = ::Ci::PipelineCreation::Inputs::SpecInputs.new(specs)
            @args = args.to_h
            @errors = []

            validate!
          end

          def errors
            @errors + @spec_inputs.errors
          end

          def valid?
            errors.none?
          end

          def to_hash
            @spec_inputs.to_params(@args)
          end

          private

          def validate!
            @spec_inputs.validate_input_params!(@args)
            return if @errors.any?

            check_if_unknown_inputs_provided!
          end

          def check_if_unknown_inputs_provided!
            unknown_inputs = @args.keys - @spec_inputs.input_names
            return if unknown_inputs.empty?

            @errors.push("unknown input arguments: #{unknown_inputs.join(', ')}")
          end
        end
      end
    end
  end
end
