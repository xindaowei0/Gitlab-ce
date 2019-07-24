# frozen_string_literal: true

module Gitlab
  module Metrics
    module Dashboard
      class ServiceSelector
        SERVICES = Gitlab::Metrics::Dashboard::Services

        class << self
          include Gitlab::Utils::StrongMemoize

          def call(params)
            return SERVICES::CustomMetricEmbedService if custom_metrics_embed?(params)
            return SERVICES::DynamicEmbedService if all_embed_params_present?(params)
            return SERVICES::DefaultEmbedService if params[:embedded]
            return SERVICES::SystemDashboardService if system_dashboard?(params[:dashboard_path])
            return SERVICES::ProjectDashboardService if params[:dashboard_path]

            default_service
          end

          private

          def default_service
            SERVICES::SystemDashboardService
          end

          def system_dashboard?(filepath)
            SERVICES::SystemDashboardService.system_dashboard?(filepath)
          end

          def custom_metrics_embed?(params)
            all_embed_params_present?(params) &&
              system_dashboard?(params[:dashboard_path]) &&
              custom_metrics_group?(params[:group])
          end

          def custom_metrics_group?(group)
            custom_metrics_group_titles.include?(group)
          end

          def all_embed_params_present?(params)
            [
              params[:embedded],
              params[:dashboard_path],
              params[:group],
              params[:title],
              params[:y_label]
            ].all?
          end

          def custom_metrics_group_titles
            strong_memoize(:custom_metrics_group_titles) do
              PrometheusMetricEnums
                .custom_group_details
                .map { |_, details| details[:group_title] }
            end
          end
        end
      end
    end
  end
end
