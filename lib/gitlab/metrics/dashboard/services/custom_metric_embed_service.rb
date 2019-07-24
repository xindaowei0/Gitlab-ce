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
          include Gitlab::Utils::StrongMemoize

          # Returns a new dashboard with only the matching
          # metrics from the system dashboard, stripped of groups.
          # @return [Hash]
          def raw_dashboard
             missing_panels!(identifiers) if panels.empty?

            { 'panel_groups' => [{ 'panels' => panels }] }
          end

          private

          def panels
            strong_memoize(:panels) do
              matching_metrics.map { |metric| panel_for_metric(metric) }
            end
          end

          def matching_metrics
            PrometheusMetricsFinder.new(
              project: project,
              group: group_key,
              title: title,
              y_label: y_label
            ).execute
          end

          def group_key
            groups = PrometheusMetricEnums.group_details

            matching_group = groups.find { |_, group_info| group_info[:group_title] == group }

            matching_group&.first
          end

          def panel_for_metric(metric)
            {
              type: DEFAULT_PANEL_TYPE,
              weight: 0,
              title: metric.title,
              y_label: metric.y_label,
              metrics: [metric.queries.first.merge(metric_id: metric.id)]
            }
          end
        end
      end
    end
  end
end
