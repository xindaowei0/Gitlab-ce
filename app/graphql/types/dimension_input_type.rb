# frozen_string_literal: true

module Types
  class DimensionInputType < BaseInputObject
    argument :as, String, required: false
    argument :column, String, required: true
  end
end
