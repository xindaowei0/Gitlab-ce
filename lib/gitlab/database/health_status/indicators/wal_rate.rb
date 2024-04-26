# frozen_string_literal: true

module Gitlab
  module Database
    module HealthStatus
      module Indicators
        class WalRate < PrometheusAlertIndicator
          private

          def enabled?
            Feature.enabled?(:db_health_check_wal_rate, type: :ops)
          end

          def sli_query_key
            :wal_rate_sli_query
          end

          def slo_key
            :wal_rate_slo
          end

          def alert_condition
            ALERT_CONDITIONS[:below]
          end

          def fetch_sli(query)
            response = client.query(query)

            return unless response

            nodes_sli = response.map do |patroni_node|
              Array.wrap(patroni_node.fetch('value', [])).second
            end

            return if nodes_sli.compact.empty?

            (nodes_sli.sum(&:to_f) / nodes_sli.size)
          end
        end
      end
    end
  end
end
