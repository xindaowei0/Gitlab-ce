# frozen_string_literal: true

module Types
  module Ci
    class JobAnalyticsSortEnum < BaseEnum
      graphql_name 'CiJobAnalyticsSort'
      description 'Values for sorting CI/CD job analytics'

      value 'NAME_ASC', 'Sort by name in ascending order.', value: :name_asc
      value 'NAME_DESC', 'Sort by name in descending order.', value: :name_desc

      value 'MEAN_DURATION_ASC',
        'Sort by mean duration in ascending order.',
        value: :mean_duration_asc

      value 'MEAN_DURATION_DESC',
        'Sort by mean duration in descending order.',
        value: :mean_duration_desc

      value 'P50_DURATION_ASC',
        'Sort by 50th percentile duration in ascending order.',
        value: :p50_duration_asc

      value 'P50_DURATION_DESC',
        'Sort by 50th percentile duration in descending order.',
        value: :p50_duration_desc

      value 'P75_DURATION_ASC',
        'Sort by 75th percentile duration in ascending order.',
        value: :p75_duration_asc

      value 'P75_DURATION_DESC',
        'Sort by 75th percentile duration in descending order.',
        value: :p75_duration_desc

      value 'P90_DURATION_ASC',
        'Sort by 90th percentile duration in ascending order.',
        value: :p90_duration_asc

      value 'P90_DURATION_DESC',
        'Sort by 90th percentile duration in descending order.',
        value: :p90_duration_desc

      value 'P95_DURATION_ASC',
        'Sort by 95th percentile duration in ascending order.',
        value: :p95_duration_asc

      value 'P95_DURATION_DESC',
        'Sort by 95th percentile duration in descending order.',
        value: :p95_duration_desc

      value 'P99_DURATION_ASC',
        'Sort by 99th percentile duration in ascending order.',
        value: :p99_duration_asc

      value 'P99_DURATION_DESC',
        'Sort by 99th percentile duration in descending order.',
        value: :p99_duration_desc

      value 'SUCCESS_RATE_ASC',
        'Sort by success rate in ascending order.',
        value: :rate_of_success_asc

      value 'SUCCESS_RATE_DESC',
        'Sort by success rate in descending order.',
        value: :rate_of_success_desc

      value 'FAILED_RATE_ASC',
        'Sort by failed rate in ascending order.',
        value: :rate_of_failed_asc

      value 'FAILED_RATE_DESC',
        'Sort by failed rate in descending order.',
        value: :rate_of_failed_desc

      value 'CANCELED_RATE_ASC',
        'Sort by canceled rate in ascending order.',
        value: :rate_of_canceled_asc

      value 'CANCELED_RATE_DESC',
        'Sort by canceled rate in descending order.',
        value: :rate_of_canceled_desc
    end
  end
end
