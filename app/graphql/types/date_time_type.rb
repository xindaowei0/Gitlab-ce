# frozen_string_literal: true

module Types
  class DateTimeType < BaseScalar # rubocop:disable Gitlab/BoundedContexts -- Established pattern for adding scalar types
    graphql_name 'DateTime'
    description 'DateTime represented in ISO 8601'

    def self.coerce_input(value, _ctx)
      return if value.nil?

      DateTime.iso8601(value)
    rescue ArgumentError, TypeError => e
      raise GraphQL::CoercionError, e.message
    end

    def self.coerce_result(value, _ctx)
      return if value.nil?

      value.iso8601
    rescue NoMethodError => e
      raise GraphQL::CoercionError, e.message
    end
  end
end
