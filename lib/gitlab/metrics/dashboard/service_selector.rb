# frozen_string_literal: true

module Gitlab
  module Metrics
    module Dashboard
      class ServiceSelector
        SERVICES = Gitlab::Metrics::Dashboard::Services

        class << self
          def call(params)
            return SERVICES::CustomMetricEmbedService if custom_metrics_embed?(params)
            return SERVICES::DynamicEmbedService if all_embed_params_present?(params)
            return SERVICES::DefaultEmbedService if params[:embedded]
            return SERVICES::SystemDashboardService if system_dashboard?(params[:dashboard_path])

            SERVICES::ProjectDashboardService
          end

          private

          def system_dashboard?(filepath)
            !filepath || SERVICES::SystemDashboardService.system_dashboard?(filepath)
          end

          def custom_metrics_embed?(params)
            all_embed_params_present?(params) &&
              system_dashboard?(params[:dashboard_path]) &&
              custom_metrics_group?(params[:group])
          end

          def custom_metrics_group?(group)
            PrometheusMetricEnums.custom_groups.keys.include?(group&.to_sym)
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
        end
      end
    end
  end
end
