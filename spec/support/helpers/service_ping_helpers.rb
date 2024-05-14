# frozen_string_literal: true

# Helpers for calculating the latest metric values from specs.
# The time frame for the metrics is modified to includes all records and events
# created on the current date (rather than only completed days.)
module ServicePingHelpers
  # Override metric timeframe from within specs
  # @param metric [Gitlab::Usage::Metric]
  def stub_metric_timeframe(metric)
    metric.send(:instrumentation_object).extend(CurrentTimeFrame)
  end

  module CurrentTimeFrame
    def weekly_time_range
      super.merge(end_date: 1.week.from_now.to_date)
    end

    def monthly_time_range
      super.merge(end_date: 1.week.from_now.to_date)
    end

    def monthly_time_range_db_params(column: nil)
      super.transform_values { 27.days.ago..1.week.from_now }
    end

    def weekly_time_range_db_params(column: nil)
      super.transform_values { 1.day.ago..1.week.from_now }
    end
  end
end
