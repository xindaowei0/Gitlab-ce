# frozen_string_literal: true

module Types
  class AnalyticsResultType < GraphQL::Schema::Object
    field :results, GraphQL::Types::JSON, null: false
    field :sql, String, null: false # temp for testing
  end
end
