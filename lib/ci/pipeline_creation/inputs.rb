# frozen_string_literal: true

module Ci
  module PipelineCreation
    module Inputs
      extend ActionView::Helpers::SanitizeHelper

      def self.parse_params(params)
        return params unless params.is_a?(Hash)

        params.transform_values do |value|
          next value unless value.is_a?(String)

          value = sanitize_value(value)

          begin
            Gitlab::Json.parse(value) # convert to number, boolean, array
          rescue JSON::ParserError
            value # we treat the value as-is as it's likely a string
          end
        end.deep_symbolize_keys # interpolator requires keys to be symbols
      end

      def self.sanitize_value(value)
        ActionView::Base.full_sanitizer.sanitize(value)
      end
      private_class_method :sanitize_value
    end
  end
end
