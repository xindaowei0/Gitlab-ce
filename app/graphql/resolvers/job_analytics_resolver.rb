# frozen_string_literal: true

module Resolvers
  class JobAnalyticsResolver < GraphQL::Schema::Resolver
    type Types::AnalyticsResultType, null: false

    argument :query, Types::AnalyticsInputType, required: true, description: 'Analytics query input.'

    def resolve(query:)
      processor = ::Analytics::QueryProcessor.new('ci_finished_builds')
      query_builder = processor.process(query.to_h)

      # Execute the query
      sql = query_builder.to_sql
      results = ClickHouse::Client.select(sql, :main)

      {
        results: results,
        sql: sql
      }
    end
  end
end
