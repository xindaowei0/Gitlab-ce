# frozen_string_literal: true

# Returns DB-supplmented dashboard info for determining
# the layout of UI. Intended entry-point for the Metrics::Dashboard
# module.
module Gitlab
  module Metrics
    module Dashboard
      class Finder
        class << self
          # Returns a formatted dashboard packed with DB info.
          # @return [Hash]
          def find(project, user, environment, dashboard_path = nil)
            service_for_path(dashboard_path)
              .new(project, user, environment: environment, dashboard_path: dashboard_path)
              .get_dashboard
          end

          # Returns a dashboard directly, without any additional
          # information from the DB.
          # @return [Hash]
          def find_raw(project, dashboard_path = nil)
            service_for_path(dashboard_path)
              .new(project, nil, dashboard_path: dashboard_path)
              .raw_dashboard
          end

          # Returns a new dashboard based on the requested
          # metric identifiers. Identifiers should correspond
          # to those found in project-defined dashboard ymls
          # or the default system dashboard.
          # @return [Hash]
          def find_metrics(projects, user, environment, metric_identifiers)
            dynamic_service.new(
              project,
              user,
              environment: environment,
              metric_identifiers: metric_identifiers
            ).get_dashboard
          end

          # Summary of all known dashboards.
          # @return [Array<Hash>] ex) [{ path: String,
          #                              display_name: String,
          #                              default: Boolean }]
          def find_all_paths(project)
            project.repository.metrics_dashboard_paths
          end

          # Summary of all known dashboards. Used to populate repo cache.
          # Prefer #find_all_paths.
          def find_all_paths_from_source(project)
            system_service.all_dashboard_paths(project)
            .+ project_service.all_dashboard_paths(project)
          end

          private

          def service_for_path(path)
            system_dashboard?(dashboard_path) ? system_service : project_service
          end

          def system_service
            Gitlab::Metrics::Dashboard::SystemDashboardService
          end

          def project_service
            Gitlab::Metrics::Dashboard::ProjectDashboardService
          end

          def dynamic_service
            Gitlab::Metrics::Dashboard::DynamicDashboardService
          end

          def system_dashboard?(filepath)
            !filepath || system_service.system_dashboard?(filepath)
          end
        end
      end
    end
  end
end
