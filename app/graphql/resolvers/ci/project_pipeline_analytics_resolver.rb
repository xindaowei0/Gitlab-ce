# frozen_string_literal: true

module Resolvers
  module Ci
    class ProjectPipelineAnalyticsResolver < BaseResolver
      include Gitlab::Graphql::Authorize::AuthorizeResource

      type Types::Ci::AnalyticsType, null: true

      PIPELINE_LIMIT = 1_000

      authorizes_object!
      authorize :read_ci_cd_analytics
      extras [:lookahead]

      alias_method :project, :object

      def resolve(lookahead: nil)
        weekly_stats = Gitlab::Ci::Charts::WeekChart.new(object)
        monthly_stats = Gitlab::Ci::Charts::MonthChart.new(object)
        yearly_stats = Gitlab::Ci::Charts::YearChart.new(object)
        pipeline_times = Gitlab::Ci::Charts::PipelineTime.new(object)

        response = {
          week_pipelines_labels: weekly_stats.labels,
          week_pipelines_totals: weekly_stats.total,
          week_pipelines_successful: weekly_stats.success,
          month_pipelines_labels: monthly_stats.labels,
          month_pipelines_totals: monthly_stats.total,
          month_pipelines_successful: monthly_stats.success,
          year_pipelines_labels: yearly_stats.labels,
          year_pipelines_totals: yearly_stats.total,
          year_pipelines_successful: yearly_stats.success,
          pipeline_times_labels: pipeline_times.labels,
          pipeline_times_values: pipeline_times.pipeline_times
        }

        if lookahead&.selects?(:duration_statistics)
          response[:duration_statistics] = duration_statistics(lookahead.selection(:duration_statistics))
        end

        response
      end

      private

      def duration_statistics(selection)
        percentiles =
          ::Types::Ci::DurationStatisticsType::PERCENTILES
            .filter_map { |p| percentile_disc_sql(selection, p) }
            .join(', ')
        completed_pipelines_durations =
          project.ci_pipelines.complete.select(:duration).order_id_desc.limit(PIPELINE_LIMIT)

        result = ::Ci::Pipeline.connection.execute <<~SQL
          SELECT #{percentiles} FROM (#{completed_pipelines_durations.to_sql}) pipelines
        SQL

        convert_percentile_durations(result)
      end

      def convert_percentile_durations(result)
        return {} unless result.count == 1

        result[0].symbolize_keys
          .transform_values { |interval| interval&.round(3)&.seconds }
      end

      def percentile_disc_sql(selection, percentile)
        percentile_id = :"p#{percentile}"

        return unless selection.selects?(percentile_id)

        "PERCENTILE_CONT(#{percentile / 100.0}) WITHIN GROUP (ORDER BY pipelines.duration) AS #{percentile_id}"
      end
    end
  end
end
