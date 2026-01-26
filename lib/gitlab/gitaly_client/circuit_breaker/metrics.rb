# frozen_string_literal: true

module Gitlab
  module GitalyClient
    class CircuitBreaker
      class Metrics
        CIRCUIT_STATES = {
          closed: 'closed',
          half_open: 'half_open',
          open: 'open'
        }.freeze

        RESULTS = {
          allowed: 'allowed',
          rejected: 'rejected',
          error: 'error'
        }.freeze

        class << self
          def track_request(endpoint:, circuit_state:, result:)
            requests_total.increment(
              endpoint: endpoint,
              circuit_state: circuit_state,
              result: result
            )
          end

          def track_state_transition(endpoint:, from_state:, to_state:)
            transitions_total.increment(
              endpoint: endpoint,
              from_state: from_state,
              to_state: to_state
            )
          end

          def track_resource_exhausted(endpoint:)
            resource_exhausted_total.increment(endpoint: endpoint)
          end

          private

          def requests_total
            @requests_total ||= ::Gitlab::Metrics.counter(
              :gitaly_circuit_breaker_requests_total,
              'Total Gitaly requests processed by circuit breaker',
              { endpoint: nil, circuit_state: nil, result: nil }
            )
          end

          def transitions_total
            @transitions_total ||= ::Gitlab::Metrics.counter(
              :gitaly_circuit_breaker_transitions_total,
              'Total number of circuit breaker state transitions',
              { endpoint: nil, from_state: nil, to_state: nil }
            )
          end

          def resource_exhausted_total
            @resource_exhausted_total ||= ::Gitlab::Metrics.counter(
              :gitaly_circuit_breaker_resource_exhausted_total,
              'Total ResourceExhausted errors tracked by circuit breaker',
              { endpoint: nil }
            )
          end
        end
      end
    end
  end
end
