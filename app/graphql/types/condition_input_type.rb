# frozen_string_literal: true

module Types
  class ConditionInputType < BaseInputObject
    argument :column, String, required: true
    argument :operator, String, required: true
    argument :value, GraphQL::Schema::Scalar, required: true
  end
end
