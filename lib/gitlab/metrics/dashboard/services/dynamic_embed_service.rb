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
          def get_raw_dashboard
            target_dashboard = base_dashboard(dashboard_path)

            missing_panel_groups! unless panel_groups = target_dashboard['panel_groups']

            target_group = panel_groups.find { |panel_group| panel_group['group'] == group }

            missing_panel_group! unless target_group
            missing_panels! unless panels = target_group['panels']

            target_panels = panels.select { |panel| panel['title'] == title && panel['y_label'] == y_label }

            missing_embed! if target_panels.empty?

            { 'panel_groups' => [{ 'panels' => target_panels }] }
          end

          private

          def base_dashboard(dashboard_path)
            Gitlab::Metrics::Dashboard::Finder.find_raw(project, dashboard_path: dashboard_path)
          end

          def missing_panel_groups!
            raise MissingPanelError.new("Missing top-level key :panel_groups in dashboard #{dashboard_path}")
          end

          def missing_panel_group!
            raise MissingPanelError.new("Missing panel_group with group #{group}")
          end

          def missing_panels!
            raise MissingPanelError.new("Missing key :panels for group #{group}")
          end

          def missing_embed!
            raise MissingPanelError.new("Missing panels matching title #{title} and label #{y_label}")
          end
        end
      end
    end
  end
end
