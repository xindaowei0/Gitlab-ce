# frozen_string_literal: true

module Types
  class MetricInputType < BaseInputObject
    argument :as, String, required: false
    argument :column, String, required: false
    argument :condition, [ConditionInputType], required: false
    argument :function, String, required: true
  end
end
