# frozen_string_literal: true

module Types
  module Ci
    class InputType < BaseInputObject
      graphql_name 'CiInput'
      description 'Attributes for defining an input.'

      argument :key,
        GraphQL::Types::String,
        required: true,
        description: 'Name of the input.'

      argument :value,
        Types::Ci::InputValueType,
        required: true,
        description: 'Value of the input.'
    end
  end
end
