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

        def instance_key(parameters: {}, **_kwargs)
          return super unless self.class.supported_parameters && parameters.present?

          ind_parameters = parameters.with_indifferent_access

          parameters_postfix = self.class.supported_parameters.map { |p| ind_parameters.fetch(p, '') }.join('_')

          "#{identifier}_#{parameters_postfix}"
        end
      end
    end
  end
end
