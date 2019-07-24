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
          include Gitlab::Utils::StrongMemoize

          # Returns a new dashboard with only the matching
          # metrics from the system dashboard, stripped of groups.
          # @return [Hash]
          def get_raw_dashboard
            not_found! if panels.empty?

            { 'panel_groups' => [{ 'panels' => panels }] }
          end

          private

          def panels
            strong_memoize(:panels) do
              not_found! unless base_dashboard
              not_found! unless groups = base_dashboard['panel_groups']
              not_found! unless matching_group = find_group(groups)
              not_found! unless all_panels = matching_group['panels']

              find_panels(all_panels)
            end
          end

          def base_dashboard
            strong_memoize(:base_dashboard) do
              Gitlab::Metrics::Dashboard::Finder.find_raw(project, dashboard_path: dashboard_path)
            end
          end

          def find_group(groups)
            groups.find { |candidate_group| candidate_group['group'] == group }
          end

          def find_panels(all_panels)
            all_panels.select { |panel| panel['title'] == title && panel['y_label'] == y_label }
          end

          def not_found!
            missing_panels!(identifiers)
          end
        end
      end
    end
  end
end
