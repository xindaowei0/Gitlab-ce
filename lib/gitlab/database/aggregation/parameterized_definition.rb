# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      module ParameterizedDefinition
        extend ActiveSupport::Concern

        included do
          class << self
            attr_accessor :supported_parameters
          end
        end

        attr_reader :parameters

        def initialize(*args, parameters: {}, **kwargs)
          super

          @parameters = parameters.map do |identifier, definition|
            unless self.class.supported_parameters&.include?(identifier)
              raise "Parameter `#{identifier}` is not in supported parameters: #{self.class.supported_parameters}"
            end

            definition.merge(identifier: identifier)
          end
        end

        def to_hash
          super.merge(parameters: parameters)
        end

        def parameterized?
          parameters.present?
        end

        def parameter(identifier)
          parameterized? && parameters.detect { |p| p[:identifier] == identifier }
        end

        def instance_parameter(param_identifier, configuration)
          return unless parameter(param_identifier) && configuration

          configuration.dig(:parameters, param_identifier)
        end

        def instance_key(configuration)
          return super unless parameterized? && configuration[:parameters].present?

          parameters_postfix = parameters.map { |p| instance_parameter(p[:identifier], configuration) || '' }.join('_')

          unless /\A\w+\z/.match?(parameters_postfix)
            parameters_postfix = OpenSSL::Digest::SHA256.hexdigest(parameters_postfix)[0...5]
          end

          "#{identifier}_#{parameters_postfix}"
        end
      end
    end
  end
end
