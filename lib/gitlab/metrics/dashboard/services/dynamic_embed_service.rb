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
        class DynamicEmbedService < Gitlab::Metrics::Dashboard::Services::BaseEmbedService
          # Returns a new dashboard with only the matching
          # metrics from the system dashboard, stripped of groups.
          # @return [Hash]
          def raw_dashboard
            target_dashboard = base_dashboard(dashboard_path)

            panel_groups = target_dashboard.try(:[], 'panel_groups')
            target_group = panel_groups.find { |panel_group| panel_group['group'] == group }

            panels = target_group.try(:[], 'panels')
            panels.select { |panel| panel['title'] == title && panel['y_label'] == y_label }

            { 'panel_groups' => [{ 'panels' => panels }] }
          end

          private

          def base_dashboard(dashboard_path)
            Gitlab::Metrics::Dashboard::Finder.find_raw(project, dashboard_path: dashboard_path)
          end
        end
      end
    end
  end
end
