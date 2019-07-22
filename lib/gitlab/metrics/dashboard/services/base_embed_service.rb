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
        class BaseEmbedService < Gitlab::Metrics::Dashboard::Services::BaseService
          # Returns a new dashboard with only the matching
          # metrics from the system dashboard, stripped of groups.
          # @return [Hash]
          def raw_dashboard
            raise NotImplementedError
          end

          def cache_key
            "dynamic_metrics_dashboard_#{stringify_identifiers}"
          end

          protected

          def dashboard_path
            params[:dashboard_path]
          end

          def group
            params[:group]
          end

          def title
            params[:title]
          end

          def y_label
            params[:y_label]
          end

          def stringify_identifiers
            metric_identifiers.flat_map(&:values).join('|')
          end
        end
      end
    end
  end
end
