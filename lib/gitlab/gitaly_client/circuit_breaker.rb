# frozen_string_literal: true

module Gitlab
  module GitalyClient
    class CircuitBreaker
      def initialize(service:, rpc:)
        @service = service
        @rpc = rpc
      end

      def call
        return yield unless enabled?
        return yield if authenticated_request?

        previous_state = current_circuit_state

        circuit.run(exception: true) do
          Metrics.track_request(endpoint: endpoint_label, circuit_state: previous_state, result: Metrics::RESULTS[:allowed])
          yield
        end
      # ServiceFailureError: Circuit is closed/half-open, request was attempted but failed.
      # Re-raise the original exception to preserve error details.
      rescue Circuitbox::ServiceFailureError => e
        Metrics.track_resource_exhausted(endpoint: endpoint_label) if e.original.is_a?(GRPC::ResourceExhausted)
        Metrics.track_request(endpoint: endpoint_label, circuit_state: previous_state, result: Metrics::RESULTS[:error])
        track_state_transition(previous_state)
        raise e.original
      # OpenCircuitError: Circuit is open due to too many failures.
      # No request was attempted. Convert to ResourceExhaustedError with context.
      rescue Circuitbox::OpenCircuitError
        Metrics.track_request(endpoint: endpoint_label, circuit_state: Metrics::CIRCUIT_STATES[:open], result: Metrics::RESULTS[:rejected])
        raise Gitlab::Git::ResourceExhaustedError, "Gitaly service temporarily unavailable. Circuit is open"
      end

      private

      attr_reader :service, :rpc

      def enabled?
        Feature.enabled?(:add_circuit_breaker_to_gitaly, Feature.current_request)
      end

      def circuit
        Circuitbox.circuit(circuit_name, circuit_options)
      end

      def circuit_name
        "gitaly:circuit_breaker:#{service}:#{rpc}"
      end

      def endpoint_label
        "#{service}:#{rpc}"
      end

      def authenticated_request?
        Gitlab::ApplicationContext.current['meta.user'].present?
      end

      def circuit_options
        {
          exceptions: [GRPC::ResourceExhausted]
        }
      end

      def current_circuit_state
        return Metrics::CIRCUIT_STATES[:open] if circuit.open?
        return Metrics::CIRCUIT_STATES[:half_open] if circuit.half_open?

        Metrics::CIRCUIT_STATES[:closed]
      end

      def track_state_transition(previous_state)
        new_state = current_circuit_state
        return if previous_state == new_state

        Metrics.track_state_transition(
          endpoint: endpoint_label,
          from_state: previous_state,
          to_state: new_state
        )
      end
    end
  end
end
