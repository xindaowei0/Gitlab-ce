# frozen_string_literal: true

module Gitlab
  module GrapeLogging
    module Loggers
      class TruncateParameters < ::GrapeLogging::Loggers::Base
        include Gitlab::EncodingHelper

        TRUNCATION_SENTINEL = ['truncated', '...'].freeze
        MAXIMUM_ARRAY_LENGTH = Gitlab::Utils::LogLimitedArray::MAXIMUM_ARRAY_LENGTH

        def parameters(request, _)
          return {} unless request.params

          truncated_params = {}
          total_length = 0
          estimator = Gitlab::Utils::JsonSizeEstimator.new(max_size: MAXIMUM_ARRAY_LENGTH)

          request.params.each do |key, value|
            param_pair = [key, value]

            # Estimate the size of this parameter pair
            begin
              param_size = estimator.estimate(param_pair)
            rescue Gitlab::Utils::JsonSizeEstimator::SizeExceededError
              truncated_params[TRUNCATION_SENTINEL[0]] = TRUNCATION_SENTINEL[1]
              break
            end

            encoded_value = utf8_encode_values(value)

            # Add the parameter and update total size
            truncated_params[key] = encoded_value
            total_length += param_size
          end

          # Replace request params with truncated version
          request.params.replace(truncated_params)

          {}
        end

        private

        def utf8_encode_values(data)
          case data
          when Hash
            data.merge!(data) { |_k, v| utf8_encode_values(v) }
          when Array
            data.map! { |v| utf8_encode_values(v) }
          when String
            encode_utf8(data)
          else
            data
          end
        end
      end
    end
  end
end
