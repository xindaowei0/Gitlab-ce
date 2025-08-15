# frozen_string_literal: true

module Resolvers
  module Ci
    class JobAnalyticsResolver < BaseResolver
      type [Types::Ci::JobAnalyticsType], null: true
      authorize :read_build

      argument :select_fields,
        [Types::Ci::JobAnalyticsFieldEnum],
        required: true,
        default_value: [:name],
        description: 'Fields to select and group by.'

      argument :aggregations,
        [Types::Ci::JobAnalyticsAggregationEnum],
        required: true,
        default_value: [:mean_duration_in_seconds, :rate_of_failed, :p95_duration_in_seconds],
        description: 'Aggregation functions to apply.'

      argument :sort,
        Types::Ci::JobAnalyticsSortEnum,
        required: false,
        description: 'Sort order for the results.'

      argument :first,
        GraphQL::Types::Int,
        required: false,
        default_value: 100,
        description: 'Number of records to return.',
        validates: { numericality: { greater_than: 0, less_than_or_equal_to: 100 } }

      def resolve(select_fields:, aggregations:, sort: nil, first: nil)
        validator_response = ::Ci::JobAnalytics::ValidatorService.new(
          select_fields,
          aggregations,
          sort
        ).execute

        return [errors: validator_response.errors] unless validator_response.success?

        ::Ci::JobAnalytics::FinderService.new(
          object.id,
          select_fields,
          aggregations,
          sort,
          first).execute
      rescue ArgumentError => e
        raise Gitlab::Graphql::Errors::ArgumentError, e.message
      end
    end
  end
end
