# frozen_string_literal: true

# Responsible for returning a filtered system dashboard
# containing only the default embedded metrics. In future,
# this class may be updated to support filtering to
# alternate metrics/panels.
#
# Why isn't this filtering in a processing stage? By filtering
# here, we ensure the dynamically-determined dashboard is cached.
#
# Use Gitlab::Metrics::Dashboard::Finder to retrive dashboards.
module Gitlab
  module Metrics
    module Dashboard
      module Services
        class CustomMetricEmbedService < Gitlab::Metrics::Dashboard::Services::BaseEmbedService
          # Returns a new dashboard with only the matching
          # metrics from the system dashboard, stripped of groups.
          # @return [Hash]
          def raw_dashboard
            { 'panel_groups' => [{ 'panels' => panels }] }
          end

          private

          def metrics
            metrics = PrometheusMetric.where(
              group: group,
              title: title,
              y_label: y_label
            )
          end

          def panels
            metrics.map do |metric|
              {
                type: 'area-chart',
                title: metric.title,
                y_label: metric.y_label,
                metrics: metric.queries.first.merge(metric_id: metric.id)
              }
            end
          end
        end
      end
    end
  end
end
