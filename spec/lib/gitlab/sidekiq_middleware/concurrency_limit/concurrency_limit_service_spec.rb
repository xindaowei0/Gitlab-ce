# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::SidekiqMiddleware::ConcurrencyLimit::ConcurrencyLimitService,
  :clean_gitlab_redis_shared_state, :clean_gitlab_redis_queues_metadata, feature_category: :global_search do
  let(:worker_class) do
    Class.new do
      def self.name
        'DummyWorker'
      end

      include ApplicationWorker
    end
  end

  let(:worker_class_name) { worker_class.name }

  let(:worker_context) do
    { 'correlation_id' => 'context_correlation_id',
      'meta.project' => 'gitlab-org/gitlab' }
  end

  let(:stored_context) do
    {
      "#{Gitlab::ApplicationContext::LOG_KEY}.project" => 'gitlab-org/gitlab',
      "correlation_id" => 'context_correlation_id'
    }
  end

  let(:worker_args) { [1, 2] }

  let(:sidekiq_pid) { 'proc-abc' }
  let(:sidekiq_tid) { 'proc-abc' }

  let(:tracking_hash) { "gitlab:{#{worker_class_name}}:executing" }
  let(:tracking_elem) { "#{sidekiq_pid}:tid:#{sidekiq_tid}" }
  let(:tracking_key) { "gitlab:{#{worker_class_name}}:#{tracking_elem}" }

  subject(:service) { described_class.new(worker_class_name) }

  before do
    stub_const(worker_class_name, worker_class)

    Thread.current[:sidekiq_capsule] = Sidekiq::Capsule.new('test', Sidekiq.default_configuration)
    allow(Thread.current[:sidekiq_capsule]).to receive(:identity).and_return(sidekiq_pid)
    allow(service).to receive(:sidekiq_tid).and_return(sidekiq_tid)
  end

  describe '.add_to_queue!' do
    subject(:add_to_queue!) { described_class.add_to_queue!(worker_class_name, worker_args, worker_context) }

    it 'calls an instance method' do
      expect_next_instance_of(described_class) do |instance|
        expect(instance).to receive(:add_to_queue!).with(worker_args, worker_context)
      end

      add_to_queue!
    end

    it 'reports prometheus metrics' do
      deferred_job_count_double = instance_double(Prometheus::Client::Counter)
      expect(Gitlab::Metrics).to receive(:counter).with(:sidekiq_concurrency_limit_deferred_jobs_total, anything)
        .and_return(deferred_job_count_double)
      expect(deferred_job_count_double).to receive(:increment).with({ worker: worker_class_name })

      add_to_queue!
    end
  end

  describe '.has_jobs_in_queue?' do
    it 'calls an instance method' do
      expect_next_instance_of(described_class) do |instance|
        expect(instance).to receive(:has_jobs_in_queue?)
      end

      described_class.has_jobs_in_queue?(worker_class_name)
    end
  end

  describe '.resume_processing!' do
    subject(:resume_processing!) { described_class.resume_processing!(worker_class_name, limit: 10) }

    it 'calls an instance method' do
      expect_next_instance_of(described_class) do |instance|
        expect(instance).to receive(:resume_processing!)
      end

      resume_processing!
    end
  end

  describe '.queue_size' do
    it 'reports the queue size' do
      expect(described_class.queue_size(worker_class_name)).to eq(0)

      service.add_to_queue!(worker_args, worker_context)

      expect(described_class.queue_size(worker_class_name)).to eq(1)

      expect { service.resume_processing!(limit: 1) }.to change { described_class.queue_size(worker_class_name) }.by(-1)
    end
  end

  describe '.track_execution_start' do
    subject(:track_execution_start) { described_class.track_execution_start(worker_class_name) }

    it 'calls an instance method' do
      expect_next_instance_of(described_class) do |instance|
        expect(instance).to receive(:track_execution_start)
      end

      track_execution_start
    end
  end

  describe '.track_execution_end' do
    subject(:track_execution_end) { described_class.track_execution_end(worker_class_name) }

    it 'calls an instance method' do
      expect_next_instance_of(described_class) do |instance|
        expect(instance).to receive(:track_execution_end)
      end

      track_execution_end
    end
  end

  describe '.concurrent_worker_count' do
    subject(:concurrent_worker_count) { described_class.concurrent_worker_count(worker_class_name) }

    it 'calls an instance method' do
      expect_next_instance_of(described_class) do |instance|
        expect(instance).to receive(:concurrent_worker_count)
      end

      concurrent_worker_count
    end
  end

  describe '.cleanup_stale_trackers' do
    subject(:cleanup_stale_trackers) { described_class.cleanup_stale_trackers(worker_class_name) }

    it 'calls an instance method' do
      expect_next_instance_of(described_class) do |instance|
        expect(instance).to receive(:cleanup_stale_trackers)
      end

      cleanup_stale_trackers
    end
  end

  describe '#add_to_queue!' do
    subject(:add_to_queue!) { service.add_to_queue!(worker_args, worker_context) }

    it 'adds a job to the set' do
      expect { add_to_queue! }
        .to change { service.queue_size }
        .from(0).to(1)
    end

    it 'adds only one unique job to the set' do
      expect do
        2.times { add_to_queue! }
      end.to change { service.queue_size }.from(0).to(1)
    end

    it 'stores context information' do
      add_to_queue!

      service.send(:with_redis) do |r|
        set_key = service.send(:redis_key)
        stored_job = service.send(:deserialize, r.lrange(set_key, 0, -1).first)

        expect(stored_job['context']).to eq(stored_context)
      end
    end
  end

  describe '#has_jobs_in_queue?' do
    it 'uses queue_size' do
      expect { service.add_to_queue!(worker_args, worker_context) }
        .to change { service.has_jobs_in_queue? }
        .from(false).to(true)
    end
  end

  describe '#resume_processing!' do
    let(:jobs) { [[1], [2], [3]] }
    let(:expected_context) { stored_context.merge(related_class: described_class.name) }

    it 'puts jobs back into the queue and respects order' do
      jobs.each do |j|
        service.add_to_queue!(j, worker_context)
      end

      expect(worker_class).to receive(:perform_async).with(1).ordered
      expect(worker_class).to receive(:perform_async).with(2).ordered
      expect(worker_class).not_to receive(:perform_async).with(3).ordered

      expect(Gitlab::SidekiqLogging::ConcurrencyLimitLogger.instance)
        .to receive(:resumed_log)
        .with(worker_class_name, [1])
      expect(Gitlab::SidekiqLogging::ConcurrencyLimitLogger.instance)
        .to receive(:resumed_log)
        .with(worker_class_name, [2])

      service.resume_processing!(limit: 2)
    end

    it 'drops a set after execution' do
      jobs.each do |j|
        service.add_to_queue!(j, worker_context)
      end

      expect(Gitlab::ApplicationContext).to receive(:with_raw_context)
        .with(expected_context)
        .exactly(jobs.count).times.and_call_original
      expect(worker_class).to receive(:perform_async).exactly(jobs.count).times

      expect { service.resume_processing!(limit: jobs.count) }
        .to change { service.has_jobs_in_queue? }.from(true).to(false)
    end
  end

  describe '#track_execution_start' do
    subject(:track_execution_start) { service.track_execution_start }

    it 'writes to Redis hash and string' do
      track_execution_start

      Gitlab::Redis::QueuesMetadata.with do |c|
        expect(c.hexists(tracking_hash, tracking_elem)).to eq(true)
        expect(c.get(tracking_key)).to eq("1")
        expect(c.ttl(tracking_key)).to be > 0
      end
    end
  end

  describe '#track_execution_end' do
    subject(:track_execution_end) { service.track_execution_end }

    before do
      service.track_execution_start
    end

    it 'clears to Redis hash and string' do
      Gitlab::Redis::QueuesMetadata.with do |c|
        expect { track_execution_end }
          .to change { c.hexists(tracking_hash, tracking_elem) }.from(true).to(false)
          .and change { c.get(tracking_key) }.from('1').to(nil)
      end
    end
  end

  describe '#concurrent_worker_count' do
    let(:size) { 10 }

    subject(:concurrent_worker_count) { service.concurrent_worker_count }

    before do
      Gitlab::Redis::QueuesMetadata.with do |c|
        c.hset(tracking_hash, (1..size).flat_map { |i| [i, i] })
      end
    end

    it 'returns hash size' do
      expect(concurrent_worker_count).to eq(size)
    end

    context 'with empty hash' do
      before do
        Gitlab::Redis::QueuesMetadata.with { |c| c.del(tracking_hash) }
      end

      it 'returns 0' do
        expect(concurrent_worker_count).to eq(0)
      end
    end
  end

  describe '#cleanup_stale_trackers' do
    let(:dangling_tid) { 4567 }
    let(:long_running_tid) { 5678 }
    let(:dangling_process_thread_id) { 'proc-abc:tid:4567' }
    let(:long_running_process_thread_id) { 'proc-abc:tid:5678' }

    # Format from https://github.com/sidekiq/sidekiq/blob/v7.2.4/lib/sidekiq/api.rb#L1180
    # The tid field in the `{pid}:work` hash contains a hash of 'payload' -> job hash.
    def generate_sidekiq_hash(factor)
      job_hash = { 'payload' => ::Gitlab::Json.dump({
        'class' => worker_class_name,
        'created_at' => Time.now.to_f - (factor * Gitlab::SidekiqMiddleware::ConcurrencyLimit::WorkerExecutionTracker::TRACKING_KEY_TTL)
      }) }

      Sidekiq.dump_json(job_hash)
    end

    subject(:cleanup_stale_trackers) { service.cleanup_stale_trackers }

    before do
      Gitlab::Redis::QueuesMetadata.with do |r|
        r.hset(tracking_hash, tracking_elem, 1)
        r.set(tracking_key, 1)

        # no tracking key present to simulate dangling and long running jobs
        r.hset(tracking_hash, dangling_process_thread_id, 1)
        r.hset(tracking_hash, long_running_process_thread_id, 1)
      end

      Gitlab::SidekiqSharding::Validator.allow_unrouted_sidekiq_calls do
        Sidekiq.redis do |r|
          r.hset("proc-abc:work", dangling_tid, generate_sidekiq_hash(0.5)) # jobs started 0.5x ttl ago
          r.hset("proc-abc:work", long_running_tid, generate_sidekiq_hash(2)) # job started more than 2x ttl ago
        end
      end
    end

    it 'only cleans up dangling keys' do
      expect { cleanup_stale_trackers }.to change { service.concurrent_worker_count }.from(3).to(2)
    end
  end

  context 'with concurrent changes to different queues' do
    let(:second_worker_class) do
      Class.new do
        def self.name
          'SecondDummyIndexingWorker'
        end

        include ApplicationWorker
      end
    end

    let(:other_subject) { described_class.new(second_worker_class.name) }

    before do
      stub_const(second_worker_class.name, second_worker_class)
    end

    it 'allows to use queues independently of each other' do
      expect { service.add_to_queue!(worker_args, worker_context) }
        .to change { service.queue_size }
        .from(0).to(1)

      expect { other_subject.add_to_queue!(worker_args, worker_context) }
        .to change { other_subject.queue_size }
        .from(0).to(1)

      expect { service.resume_processing!(limit: 1) }.to change { service.has_jobs_in_queue? }
        .from(true).to(false)

      expect { other_subject.resume_processing!(limit: 1) }.to change { other_subject.has_jobs_in_queue? }
        .from(true).to(false)
    end
  end
end
