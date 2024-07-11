# frozen_string_literal: true

module Types
  module Ci
    # rubocop: disable Graphql/AuthorizeTypes -- this type is authorized by the resolver
    class AnalyticsType < BaseObject
      graphql_name 'PipelineAnalytics'

      field :month_pipelines, Types::Ci::AnalyticsPeriodType, null: true,
        description: 'Pipeline analytics for the last month.', alpha: { milestone: '17.2' }
      field :week_pipelines, Types::Ci::AnalyticsPeriodType, null: true,
        description: 'Pipeline analytics for the last week.', alpha: { milestone: '17.2' }
      field :year_pipelines, Types::Ci::AnalyticsPeriodType, null: true,
        description: 'Pipeline analytics for the last year.', alpha: { milestone: '17.2' }

      field :month_pipelines_labels, [GraphQL::Types::String], null: true,
        description: 'Labels for the monthly pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.monthlyPipelines', milestone: '17.2' }
      field :month_pipelines_successful, [GraphQL::Types::Int], null: true,
        description: 'Total monthly successful pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.monthlyPipelines', milestone: '17.2' }
      field :month_pipelines_totals, [GraphQL::Types::Int], null: true,
        description: 'Total monthly pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.monthlyPipelines', milestone: '17.2' }
      field :pipeline_times_labels, [GraphQL::Types::String], null: true,
        description: 'Pipeline times labels.'
      field :pipeline_times_values, [GraphQL::Types::Int], null: true,
        description: 'Pipeline times.'
      field :week_pipelines_labels, [GraphQL::Types::String], null: true,
        description: 'Labels for the weekly pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.weeklyPipelines', milestone: '17.2' }
      field :week_pipelines_successful, [GraphQL::Types::Int], null: true,
        description: 'Total weekly successful pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.weeklyPipelines', milestone: '17.2' }
      field :week_pipelines_totals, [GraphQL::Types::Int], null: true,
        description: 'Total weekly pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.weeklyPipelines', milestone: '17.2' }
      field :year_pipelines_labels, [GraphQL::Types::String], null: true,
        description: 'Labels for the yearly pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.yearlyPipelines', milestone: '17.2' }
      field :year_pipelines_successful, [GraphQL::Types::Int], null: true,
        description: 'Total yearly successful pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.yearlyPipelines', milestone: '17.2' }
      field :year_pipelines_totals, [GraphQL::Types::Int], null: true,
        description: 'Total yearly pipeline count.',
        deprecated: { reason: :renamed, replacement: 'PipelineAnalytics.yearlyPipelines', milestone: '17.2' }
    end
    # rubocop: enable Graphql/AuthorizeTypes
  end
end
