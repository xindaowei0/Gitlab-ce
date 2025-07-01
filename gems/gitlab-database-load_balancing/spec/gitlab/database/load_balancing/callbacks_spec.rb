# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::LoadBalancing::Callbacks do
  # Around each example, reset the state of the callbacks so that specs don't pollute state
  around do |example|
    logger_proc = described_class.logger_proc
    metrics_host_gauge_proc = described_class.metrics_host_gauge_proc
    track_exception_proc = described_class.track_exception_proc
    set_wal_for_proc = described_class.set_wal_for_proc
    get_wal_for_proc = described_class.get_wal_for_proc
    del_wal_for_proc = described_class.del_wal_for_proc
    check_feature_flag = described_class.check_feature_flag

    example.run

    described_class.configure! do |cb|
      cb.logger_proc = logger_proc
      cb.metrics_host_gauge_proc = metrics_host_gauge_proc
      cb.track_exception_proc = track_exception_proc
      cb.set_wal_for_proc = set_wal_for_proc
      cb.get_wal_for_proc = get_wal_for_proc
      cb.del_wal_for_proc = del_wal_for_proc
      cb.check_feature_flag = check_feature_flag
    end
  end

  describe '#feature_enabled?' do
    # rubocop:disable Lint/UnusedBlockArgument -- type here mirrors the type kwarg in the real callback
    let(:check_flag) { ->(_key, _thing, type: nil) { false } }
    # rubocop:enable Lint/UnusedBlockArgument

    before do
      described_class.configure! do |cb|
        cb.check_feature_flag = check_flag
      end
    end

    it 'passes through feature flag calls for load_balancer_ feature flags' do
      expect(check_flag).to receive(:call).with(:load_balancer_some_flag, anything, type: anything)
      described_class.feature_enabled?(:load_balancer_some_flag)
    end

    it 'raises an exception for non-load_balancer feature flags' do
      expect { described_class.feature_enabled?(:other_flag) }.to raise_error(/Unsupported feature flag/)
    end
  end
end
