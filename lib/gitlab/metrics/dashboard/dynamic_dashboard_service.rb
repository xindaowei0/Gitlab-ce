# frozen_string_literal: true

# Searches a projects repository for a metrics dashboard and formats the output.
# Expects any custom dashboards will be located in `.gitlab/dashboards`
# Use Gitlab::Metrics::Dashboard::Finder to retrive dashboards.
module Gitlab
  module Metrics
    module Dashboard
      class DynamicDashboardService < Gitlab::Metrics::Dashboard::BaseService
        def raw_dashboard
          all_panels = []

          params[:metric_identifiers].each do |metric_identifier|
            Gitlab::Metrics::Dashboard::Finder.find_all_paths.each do |path_info|
              dashboard = Gitlab::Metrics::Dashboard::Finder.raw_dashboard
              panels = dashboard[:panel_groups].map { |group| group[:panels] }.flatten

              all_panels.concat(panels)
            end
          end

          { panel_groups: [{ panels: all_panels }] }
        end

        def cache_key
          "dynamic_metrics_dashboard_#{project.id}_#{metric_identifiers.join('_')}"
        end

        def path_available?
          true
        end

        def metric_identifiers
          params[:metric_identifiers]
        end
      end
    end
  end
end
