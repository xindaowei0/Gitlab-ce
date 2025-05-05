# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Metrics::Samplers::ConcurrencyLimitSampler, :clean_gitlab_redis_shared_state,
  feature_category: :scalability do
  include ExclusiveLeaseHelpers
  let(:workers_with_limits) { [Import::ReassignPlaceholderUserRecordsWorker] * 5 }
  let(:lease_key) { 'gitlab/metrics/samplers/concurrency_limit_sampler' }
  let(:sampler) { described_class.new }

  subject(:sample) { sampler.sample }

  before do
    allow(Kernel).to receive(:sleep)
  end

  it_behaves_like 'metrics sampler', 'CONCURRENCY_LIMIT_SAMPLER'

  describe '#sample' do
    before do
      allow(Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkersMap)
          .to receive(:workers).and_return(workers_with_limits)
      allow(sampler.exclusive_lease).to receive(:exists?).and_return(true, false)
    end

    it 'fetches data for each worker and sets gauge' do
      expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkersMap)
          .to receive(:workers).and_return(workers_with_limits)

      expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
        .to receive(:queue_size).exactly(workers_with_limits.size).times.and_return(1)
      expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
          .to receive(:concurrent_worker_count).exactly(workers_with_limits.size).times.and_return(1)

      queue_size_gauge_double = instance_double(Prometheus::Client::Gauge)
      expect(Gitlab::Metrics).to receive(:gauge)
        .once
        .with(:sidekiq_concurrency_limit_queue_jobs, anything)
        .and_return(queue_size_gauge_double)
      expect(queue_size_gauge_double).to receive(:set)
        .with({ worker: anything }, 1)
        .exactly(workers_with_limits.size).times
      expect(queue_size_gauge_double).to receive(:set)
                                           .with({ worker: anything }, 0)
                                           .exactly(workers_with_limits.size).times

      concurrency_gauge_double = instance_double(Prometheus::Client::Gauge)
      expect(Gitlab::Metrics).to receive(:gauge)
        .once
        .with(:sidekiq_concurrency_limit_current_concurrent_jobs, anything)
        .and_return(concurrency_gauge_double)
      expect(concurrency_gauge_double).to receive(:set)
        .with({ worker: anything }, 1)
        .exactly(workers_with_limits.size).times
      expect(concurrency_gauge_double).to receive(:set)
                                            .with({ worker: anything }, 0)
                                            .exactly(workers_with_limits.size).times

      sample
    end

    context 'on empty data' do
      it 'fetches data for each worker and only set gauge to 0' do
        expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkersMap)
          .to receive(:workers).and_return(workers_with_limits)

        expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
          .to receive(:queue_size).exactly(workers_with_limits.size).times.and_return(0)
        expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
          .to receive(:concurrent_worker_count).exactly(workers_with_limits.size).times.and_return(0)

        queue_size_gauge_double = instance_double(Prometheus::Client::Gauge)
        expect(Gitlab::Metrics).to receive(:gauge)
                                     .once
                                     .with(:sidekiq_concurrency_limit_queue_jobs, anything)
                                     .and_return(queue_size_gauge_double)
        expect(queue_size_gauge_double).to receive(:set)
                                             .with({ worker: anything }, 0)
                                             .exactly(workers_with_limits.size).times

        concurrency_gauge_double = instance_double(Prometheus::Client::Gauge)
        expect(Gitlab::Metrics).to receive(:gauge)
                                     .once
                                     .with(:sidekiq_concurrency_limit_current_concurrent_jobs, anything)
                                     .and_return(concurrency_gauge_double)
        expect(concurrency_gauge_double).to receive(:set)
                                              .with({ worker: anything }, 0)
                                              .exactly(workers_with_limits.size).times

        expect(Gitlab::Metrics).not_to receive(:gauge)

        sample
      end
    end

    context 'when lease can be obtained' do
      before do
        stub_exclusive_lease(lease_key, timeout: described_class::LEASE_TIMEOUT)
      end

      it 'calls concurrent_limit_service methods' do
        expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
          .to receive(:queue_size)
          .exactly(workers_with_limits.size)
          .and_call_original
        expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
          .to receive(:concurrent_worker_count)
          .exactly(workers_with_limits.size)
          .and_call_original

        sample
      end
    end

    context 'when exclusive lease cannot be obtained' do
      before do
        stub_exclusive_lease_taken(lease_key, timeout: described_class::LEASE_TIMEOUT)
      end

      it 'does not call concurrent_limit_service' do
        expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService).not_to receive(:queue_size)
        expect(Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService)
          .not_to receive(:concurrent_worker_count)

        sample
      end
    end
  end
end
