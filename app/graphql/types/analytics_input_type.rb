# frozen_string_literal: true

module Types
  class AnalyticsInputType < GraphQL::Schema::InputObject
    argument :dimensions, [DimensionInputType], required: false
    argument :metrics, [MetricInputType], required: false
    argument :filter, [FilterInputType], required: false
    argument :orderBy, [[OrderByInputType]], required: false
    argument :limit, Integer, required: false
    argument :offset, Integer, required: false, default_value: 0
  end

end
