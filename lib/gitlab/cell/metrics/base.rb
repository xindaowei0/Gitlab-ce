# frozen_string_literal: true

module Gitlab
  module Cell
    module Metrics
      class Base
        def execute
          raise 'The subclass must provide concrete implementation'
        end

        private

        def metrics
          @metrics ||= ::Gitlab::Cell::PrometheusMetrics
        end

        def enabled?
          Gitlab.config.topology_service_enabled? && Gitlab.config.has_configured_cell? && cell_info.present?
        end

        def cell_name
          cell_info.name
        end

        def cell_info
          @cell_info ||= Gitlab::TopologyServiceClient::CellService.new.get_cell_info
        end
      end
    end
  end
end
