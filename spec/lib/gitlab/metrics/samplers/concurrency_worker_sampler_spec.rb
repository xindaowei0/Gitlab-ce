# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Metrics::Samplers::ConcurrencyWorkerSampler, feature_category: :global_search do
  subject(:sampler) { described_class.new }

  it_behaves_like 'metrics sampler', 'CONCURRENCY_WORKER_SAMPLER'

  describe '#sample' do
    let_it_be(:worker_class) do
      Class.new do
        def self.name
          'TestConcurrencyLimitWorker'
        end

        include ApplicationWorker

        concurrency_limit -> { 60 }

        def perform(*); end
      end
    end

    it 'returns nil if the feature flag is disabled' do
      stub_feature_flags(sidekiq_concurrency_limit_middleware: false)

      expect(Gitlab::Metrics).not_to receive(:gauge)
      expect(sampler.sample).to be_nil
    end

    it 'records metrics for each worker' do
      expect(::Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
        .to receive(:queue_size).with('TestConcurrencyLimitWorker').and_return(60)
      awaiting_gauge_double = instance_double(Prometheus::Client::Gauge)
      expect(Gitlab::Metrics).to receive(:gauge)
        .with(:sidekiq_concurrency_limit_queue_size, anything, { worker: 'TestConcurrencyLimitWorker' }, :max)
        .and_return(awaiting_gauge_double)
      expect(awaiting_gauge_double).to receive(:set).with({}, 60)

      sampler.sample
    end
  end
end
