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
            p = panels
            raise MissingPanelError.new('The panel aint here') if p.empty?
            { 'panel_groups' => [{ 'panels' => p }] }
          end

          private

          def group_id
            key, _ = PrometheusMetricEnums.group_details.find do |group_key, group_info|
              group_info[:group_title] == group
            end

            key
          end

          def metrics
            PrometheusMetric.where(
              group: group_id,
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
                weight: 0,
                metrics: [metric.queries.first.merge(metric_id: metric.id)]
              }
            end
          end
        end
      end
    end
  end
end
