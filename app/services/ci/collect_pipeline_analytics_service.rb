# frozen_string_literal: true

module Ci
  class CollectPipelineAnalyticsService
    TIME_BUCKETS_LIMIT = (1.year / 1.hour) + 1 # +1 to add some error margin
    STATUS_GROUPS = %i[success failed other].freeze

    def initialize(current_user:, project:, from_time:, to_time:, status_groups: [:all])
      @current_user = current_user
      @project = project
      @status_groups = status_groups
      @from_time ||= from_time || 1.week.ago.utc
      @to_time ||= to_time || Time.now.utc
    end

    def execute
      return ServiceResponse.error(message: 'Project must be specified') unless @project

      unless ::Gitlab::ClickHouse.configured?
        return ServiceResponse.error(message: 'ClickHouse database is not configured')
      end

      return ServiceResponse.error(message: 'Not allowed') unless allowed?

      if (@to_time - @from_time) / 1.hour > TIME_BUCKETS_LIMIT
        return ServiceResponse.error(message: "Maximum of #{TIME_BUCKETS_LIMIT} 1-hour intervals can be requested")
      end

      ServiceResponse.success(payload: { aggregate: calculate_aggregate })
    end

    private

    STATUS_GROUP_TO_STATUSES = { success: %w[success], failed: %w[failed], other: %w[canceled skipped] }.freeze
    private_constant :STATUS_GROUP_TO_STATUSES

    STATUS_TO_STATUS_GROUP = {
      'success' => :success, 'failed' => :failed, 'canceled' => :other, 'skipped' => :other
    }.freeze
    private_constant :STATUS_TO_STATUS_GROUP

    def allowed?
      @current_user&.can?(:read_ci_cd_analytics, @project)
    end

    def clickhouse_model
      ::ClickHouse::Models::Ci::FinishedPipelinesHourly
    end

    def calculate_aggregate
      result = @status_groups.index_with(0)
      query = clickhouse_model.for_project(@project).within_dates(@from_time, @to_time)
      if @status_groups.include?(:all)
        all_query = query.select(query.count_pipelines_function.as('all'))
        result[:all] = ::ClickHouse::Client.select(all_query.to_sql, :main).first['all']
      end

      if @status_groups.intersect?(STATUS_GROUPS)
        query = query
          .select(:status, query.count_pipelines_function.as('count'))
          .by_status(@status_groups.flat_map { |status_group| STATUS_GROUP_TO_STATUSES[status_group] }.compact)
          .group_by_status

        result.merge!(
          ::ClickHouse::Client.select(query.to_sql, :main)
            .map(&:values).to_h.transform_keys { |status| STATUS_TO_STATUS_GROUP[status] }
        )
      end

      result
    end
  end
end
