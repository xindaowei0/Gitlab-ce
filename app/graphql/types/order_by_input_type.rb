# frozen_string_literal: true

module Types
  class OrderByInputType < BaseInputObject
    argument :column, String, required: true
    argument :desc, Boolean, required: false, default_value: false
  end
end
