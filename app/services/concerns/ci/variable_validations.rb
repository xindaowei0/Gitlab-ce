# frozen_string_literal: true

module Ci
  module VariableValidations
    ValidationError = Class.new(StandardError)

    def validate_masked_and_hidden_create!(requested_masked_attribute, requested_hidden_attribute)
      return unless requested_masked_attribute == false && requested_hidden_attribute == true

      raise ValidationError, 'Masked attribute should be true when variable is hidden'
    end

    def validate_masked_and_hidden_update!(variable, requested_masked_attribute, requested_hidden_attribute)
      return if variable.hidden? == false && requested_hidden_attribute.blank?
      return if variable.hidden? && (requested_hidden_attribute == true || requested_hidden_attribute.nil?) &&
        (requested_masked_attribute.nil? || variable.masked == requested_masked_attribute)

      raise ValidationError,
        'It is not possible to update the hidden variable or change any other variable attributes ' \
        'while the hidden attribute is enabled.'
    end
  end
end
