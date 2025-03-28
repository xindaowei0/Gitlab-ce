# frozen_string_literal: true

module Ci
  module PipelineCreation
    class PushOptions
      def initialize(push_options = {})
        @push_options = push_options
      end

      def variables
        raw_push_options_variables = push_options.dig(:ci, :variable)
        return [] unless raw_push_options_variables

        raw_vars = extract_key_value_pairs_from_push_option(raw_push_options_variables)

        raw_vars.map do |key, value|
          { "key" => key, "variable_type" => "env_var", "secret_value" => value }
        end
      end

      def inputs
        raw_push_options_inputs = push_options.dig(:ci, :input)
        return unless raw_push_options_inputs

        raw_inputs = extract_key_value_pairs_from_push_option(raw_push_options_inputs)
        ::Ci::PipelineCreation::Inputs.parse_params(raw_inputs.to_h)
      end

      def to_h
        push_options
      end

      private

      attr_reader :push_options

      def extract_key_value_pairs_from_push_option(push_option)
        result = []
        return result unless push_option

        push_option.each_key do |raw_value|
          key, value = raw_value.to_s.split("=", 2)
          next if key.blank? || value.nil?

          result << [key, value]
        end

        result
      end
    end
  end
end
