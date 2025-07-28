# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::StackProf, feature_category: :shared do
  describe '.install' do
    subject(:install) { described_class.install }

    it "initiates a startup hook on Puma workers" do
      allow(Gitlab::Runtime).to receive(:sidekiq?).and_return(false)
      expect(Gitlab::Cluster::LifecycleEvents).to receive(:on_worker_start)

      install
    end

    it "initiates a startup hook on Sidekiq workers" do
      sidekiq_config = instance_double(Sidekiq::Config, "Sidekiq Config")

      allow(Gitlab::Runtime).to receive(:sidekiq?).and_return(true)
      allow(Sidekiq).to receive(:configure_server).and_yield(sidekiq_config)

      expect(Gitlab::Cluster::LifecycleEvents).not_to receive(:on_worker_start)
      expect(sidekiq_config).to receive(:on).with(:startup).and_yield

      install
    end
  end

  describe '.on_worker_start' do
    subject(:on_worker_start) { described_class.on_worker_start }

    before do
      allow(described_class).to receive(:log_event)
    end

    it 'creates a log_event on startup' do
      expect(described_class).to receive(:log_event).with("listening for SIGUSR2 signal")

      on_worker_start
    end

    it 'creates a Thread that aborts on exception' do
      thread = instance_double(Thread)
      allow(Thread).to receive(:new).and_return(thread)

      expect(thread).to receive(:abort_on_exception=).with(true)

      on_worker_start
    end

    it 'logs the exception' do
      read_double = instance_double(IO)
      write_double = instance_double(IO)

      allow(IO).to receive(:pipe).and_return([read_double, write_double])
      allow(write_double).to receive(:write).with(".")
      allow(read_double).to receive(:wait_readable).and_return(true)
      allow(read_double).to receive(:getbyte).and_raise(StandardError)

      expect(described_class).to receive(:log_event).with(/stackprof failed/)

      on_worker_start
    end

    it 'creates a Thread to start StackProf profile when StackProf is not running' do
      handler = nil
      allow(Signal).to receive(:trap).with("SIGUSR2") { |&block| handler = block }
      expect(described_class).to receive(:log_event).with('starting profile',
        { profile_interval: described_class::DEFAULT_INTERVAL_US,
          profile_mode: described_class::DEFAULT_MODE,
          profile_timeout: described_class::DEFAULT_TIMEOUT_SEC })

      expect(::StackProf).to receive(:start).with(mode: described_class::DEFAULT_MODE, raw: true,
        interval: described_class::DEFAULT_INTERVAL_US)

      on_worker_start
      handler.call
    end

    it 'creates a Thread to stop StackProf profile when StackProf is already running.' do
      handler = nil
      allow(Signal).to receive(:trap).with("SIGUSR2") { |&block| handler = block }
      allow(::StackProf).to receive(:running?).and_return(true)

      expect(described_class).to receive(:log_event).with('stopping profile',
        hash_including(profile_timeout_s: described_class::DEFAULT_TIMEOUT_SEC))
      expect(::StackProf).to receive(:stop)
      expect(::StackProf).to receive(:results)

      on_worker_start
      handler.call
    end
  end

  describe '.log_event' do
    subject(:log_event) { described_class.log_event('test event', labels) }

    let(:labels) { { label1: 'test1', label2: nil } }

    context 'when a label is nil' do
      it 'removes the label with nil value and logs the event' do
        allow(Process).to receive(:pid).and_return(12345)

        expected_log = {
          event: 'stackprof',
          message: 'test event',
          pid: 12345,
          label1: 'test1'
        }

        expect(Gitlab::AppJsonLogger).to receive(:info).with(expected_log)

        log_event
      end
    end
  end

  describe '.interval' do
    context 'when mode is :object' do
      subject(:interval) { described_class.interval(:object) }

      it "returns DEFAULT_INTERVAL_EVENTS" do
        expect(interval).to eq(described_class::DEFAULT_INTERVAL_EVENTS)
      end
    end

    context "when mode is not :object" do
      subject(:interval) { described_class.interval(:cpu) }

      it "returns DEFAULT_INTERVAL_US" do
        expect(interval).to eq(described_class::DEFAULT_INTERVAL_US)
      end
    end
  end
end
