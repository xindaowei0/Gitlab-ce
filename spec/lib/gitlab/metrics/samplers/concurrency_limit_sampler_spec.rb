# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Metrics::Samplers::ConcurrencyLimitSampler, feature_category: :scalability do
  let(:workers_with_limits) { [Import::ReassignPlaceholderUserRecordsWorker] * 5 }

  subject(:sample) { described_class.new.sample }

  it_behaves_like 'metrics sampler', 'CONCURRENCY_LIMIT_SAMPLER'

  describe '#sample' do
    it 'fetches data for each worker' do
      expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkersMap)
          .to receive(:workers).and_return(workers_with_limits)

      expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkersMap)
          .to receive(:limit_for).exactly(workers_with_limits.size).times
      expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
          .to receive(:queue_size).exactly(workers_with_limits.size).times
      expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
          .to receive(:concurrent_worker_count).exactly(workers_with_limits.size).times

      sample
    end

    it 'sets gauge values using memoized gauge' do
      queue_size_gauge_double = instance_double(Prometheus::Client::Gauge)
      expect(Gitlab::Metrics).to receive(:gauge).once
                                                .with(:sidekiq_concurrency_limit_queue_jobs, anything, {}, :max)
                                                .and_return(queue_size_gauge_double)
      expect(queue_size_gauge_double).to receive(:set).with({ worker: anything }, anything)

      limit_gauge_double = instance_double(Prometheus::Client::Gauge)
      expect(Gitlab::Metrics).to receive(:gauge).once
                                                .with(:sidekiq_concurrency_limit_max_concurrent_jobs, anything, {})
                                                .and_return(limit_gauge_double)
      expect(limit_gauge_double).to receive(:set).with({ worker: anything }, anything)

      concurrency_gauge_double = instance_double(Prometheus::Client::Gauge)
      expect(Gitlab::Metrics).to receive(:gauge)
        .once
        .with(:sidekiq_concurrency_limit_current_concurrent_jobs, anything, {})
        .and_return(concurrency_gauge_double)
      expect(concurrency_gauge_double).to receive(:set).with({ worker: anything }, anything)

      sample
    end
  end
end
