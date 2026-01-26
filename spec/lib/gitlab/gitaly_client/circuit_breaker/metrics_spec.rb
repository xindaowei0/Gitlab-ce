# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::GitalyClient::CircuitBreaker::Metrics, feature_category: :gitaly do
  let(:endpoint) { 'ref_service:find_branch' }

  describe '.track_request' do
    it 'increments the requests_total counter' do
      counter = instance_double(Prometheus::Client::Counter)
      allow(described_class).to receive(:requests_total).and_return(counter)
      allow(counter).to receive(:increment)

      described_class.track_request(endpoint: endpoint, circuit_state: 'closed', result: 'allowed')

      expect(counter).to have_received(:increment).with(
        endpoint: endpoint,
        circuit_state: 'closed',
        result: 'allowed'
      )
    end
  end

  describe '.track_state_transition' do
    it 'increments the transitions_total counter' do
      counter = instance_double(Prometheus::Client::Counter)
      allow(described_class).to receive(:transitions_total).and_return(counter)
      allow(counter).to receive(:increment)

      described_class.track_state_transition(endpoint: endpoint, from_state: 'closed', to_state: 'open')

      expect(counter).to have_received(:increment).with(
        endpoint: endpoint,
        from_state: 'closed',
        to_state: 'open'
      )
    end
  end

  describe '.track_resource_exhausted' do
    it 'increments the resource_exhausted_total counter' do
      counter = instance_double(Prometheus::Client::Counter)
      allow(described_class).to receive(:resource_exhausted_total).and_return(counter)
      allow(counter).to receive(:increment)

      described_class.track_resource_exhausted(endpoint: endpoint)

      expect(counter).to have_received(:increment).with(endpoint: endpoint)
    end
  end

  describe 'metric definitions' do
    it 'creates requests_total counter with correct attributes' do
      expect(Gitlab::Metrics).to receive(:counter).with(
        :gitaly_circuit_breaker_requests_total,
        'Total Gitaly requests processed by circuit breaker',
        { endpoint: nil, circuit_state: nil, result: nil }
      ).and_call_original

      # Reset memoized counter to trigger creation
      described_class.instance_variable_set(:@requests_total, nil)
      described_class.send(:requests_total)
    end

    it 'creates transitions_total counter with correct attributes' do
      expect(Gitlab::Metrics).to receive(:counter).with(
        :gitaly_circuit_breaker_transitions_total,
        'Total number of circuit breaker state transitions',
        { endpoint: nil, from_state: nil, to_state: nil }
      ).and_call_original

      described_class.instance_variable_set(:@transitions_total, nil)
      described_class.send(:transitions_total)
    end

    it 'creates resource_exhausted_total counter with correct attributes' do
      expect(Gitlab::Metrics).to receive(:counter).with(
        :gitaly_circuit_breaker_resource_exhausted_total,
        'Total ResourceExhausted errors tracked by circuit breaker',
        { endpoint: nil }
      ).and_call_original

      described_class.instance_variable_set(:@resource_exhausted_total, nil)
      described_class.send(:resource_exhausted_total)
    end
  end
end
