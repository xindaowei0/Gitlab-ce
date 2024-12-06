# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::StatActivity,
  :clean_gitlab_redis_shared_state, feature_category: :database do
  describe '.write' do
    it 'initialises and calls instance method #write' do
      expect_next_instance_of(described_class) do |inst|
        expect(inst).to receive(:write)
      end

      described_class.write(:main, [])
    end
  end

  describe '#write' do
    subject(:sampler) { described_class.new(:main) }

    let(:response) do
      [
        { 'application' => 'sidekiq', 'endpoint' => 'WorkerA', 'database' => 'gitlabhq_test',
          'state' => 'active', 'count' => 10 },
        { 'application' => 'sidekiq', 'endpoint' => 'WorkerB', 'database' => 'gitlabhq_test',
          'state' => 'active', 'count' => 10 },
        { 'application' => 'sidekiq', 'endpoint' => 'WorkerB', 'database' => 'gitlabhq_test',
          'state' => 'idle', 'count' => 10 },
        { 'application' => 'sidekiq', 'endpoint' => 'WorkerA', 'database' => 'gitlabhq_test_ci',
          'state' => 'active', 'count' => 10 }
      ]
    end

    let(:alt_response) do
      [
        { 'application' => 'sidekiq', 'endpoint' => 'WorkerA', 'database' => 'gitlabhq_test',
          'state' => 'active', 'count' => 20 },
        { 'application' => 'sidekiq', 'endpoint' => 'WorkerB', 'database' => 'gitlabhq_test',
          'state' => 'active', 'count' => 20 },
        { 'application' => 'sidekiq', 'endpoint' => 'WorkerB', 'database' => 'gitlabhq_test',
          'state' => 'idle', 'count' => 20 },
        { 'application' => 'sidekiq', 'endpoint' => 'WorkerA', 'database' => 'gitlabhq_test_ci',
          'state' => 'active', 'count' => 20 }
      ]
    end

    let(:hash_key) { "gitlab:pg_stat_sampler:main:sidekiq:samples" }

    it 'writes data into redis and prevents writes within the sampling window' do
      travel_to(Time.now.utc) do
        expect(sampler.write(response)).not_to be_nil
      end

      Gitlab::Redis::SharedState.with do |r|
        hash = r.hgetall(hash_key)
        expect(Gitlab::Json.parse(hash['gitlabhq_test']).pluck('payload'))
            .to match_array([{ 'WorkerA' => { 'active' => 10 }, 'WorkerB' => { 'active' => 10, 'idle' => 10 } }])

        expect(Gitlab::Json.parse(hash['gitlabhq_test_ci']).pluck('payload'))
            .to eq([{ 'WorkerA' => { 'active' => 10 } }])
      end
    end

    context 'when data already exists in the redis hash' do
      before do
        sampler.write(response)
      end

      it 'appends to existing data' do
        expect(sampler.write(alt_response)).not_to be_nil

        Gitlab::Redis::SharedState.with do |r|
          hash = r.hgetall(hash_key)

          expect(Gitlab::Json.parse(hash['gitlabhq_test']).pluck('payload'))
              .to match_array([
                { 'WorkerA' => { 'active' => 10 }, 'WorkerB' => { 'active' => 10, 'idle' => 10 } },
                { 'WorkerA' => { 'active' => 20 }, 'WorkerB' => { 'active' => 20, 'idle' => 20 } }
              ])

          expect(Gitlab::Json.parse(hash['gitlabhq_test_ci']).pluck('payload'))
              .to match_array([{ 'WorkerA' => { 'active' => 10 } }, { 'WorkerA' => { 'active' => 20 } }])
        end
      end

      it 'drops data outside of window' do
        travel_to(Time.now.utc + described_class::SAMPLING_WINDOW_SECONDS + 1) do
          expect(sampler.write(alt_response)).not_to be_nil
        end

        Gitlab::Redis::SharedState.with do |r|
          hash = r.hgetall(hash_key)

          expect(Gitlab::Json.parse(hash['gitlabhq_test']).pluck('payload'))
              .to match_array([{ 'WorkerA' => { 'active' => 20 }, 'WorkerB' => { 'active' => 20, 'idle' => 20 } }])

          expect(Gitlab::Json.parse(hash['gitlabhq_test_ci']).pluck('payload'))
              .to match_array([{ 'WorkerA' => { 'active' => 20 } }])
        end
      end
    end
  end

  describe '#get_predominant_workers' do
    let(:connection_name) { :main }
    let(:samples_clear_winner) do
      [
        {
          'created_at' => Time.now.utc.to_i - 60,
          'payload' => {
            'WorkerA' => { 'active' => 2, 'idle' => 1 },
            'WorkerB' => { 'active' => 100, 'idle in transaction' => 3 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 45,
          'payload' => {
            'WorkerA' => { 'active' => 2, 'idle' => 1 },
            'WorkerB' => { 'active' => 100, 'idle in transaction' => 4 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 30,
          'payload' => {
            'WorkerA' => { 'active' => 2, 'idle' => 1 },
            'WorkerB' => { 'active' => 100, 'idle in transaction' => 4 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 15,
          'payload' => {
            'WorkerA' => { 'active' => 2, 'idle' => 1 },
            'WorkerB' => { 'active' => 100, 'idle in transaction' => 4 }
          }
        }
      ]
    end

    let(:samples_unclear_predominant) do
      [
        {
          'created_at' => Time.now.utc.to_i - 60,
          'payload' => {
            'WorkerA' => { 'active' => 2, 'idle' => 1 },
            'WorkerB' => { 'active' => 3, 'idle in transaction' => 3 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 45,
          'payload' => {
            'WorkerA' => { 'active' => 5, 'idle' => 1 },
            'WorkerB' => { 'active' => 2, 'idle in transaction' => 1 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 30,
          'payload' => {
            'WorkerA' => { 'active' => 5, 'idle' => 1 },
            'WorkerB' => { 'active' => 5, 'idle in transaction' => 4 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 15,
          'payload' => {
            'WorkerA' => { 'active' => 5, 'idle' => 1 },
            'WorkerB' => { 'active' => 5, 'idle in transaction' => 4 }
          }
        }
      ]
    end

    let(:samples_insufficient) do
      {
        'created_at' => Time.now.utc.to_i - 15,
        'payload' => {
          'WorkerA' => { 'active' => 5, 'idle' => 1 },
          'WorkerB' => { 'active' => 5, 'idle in transaction' => 4 }
        }
      }
    end

    let(:samples_clear_winner_idle_in_transaction) do
      [
        {
          'created_at' => Time.now.utc.to_i - 60,
          'payload' => {
            'WorkerA' => { 'idle in transaction' => 100 },
            'WorkerB' => { 'active' => 10, 'idle in transaction' => 3 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 45,
          'payload' => {
            'WorkerA' => { 'idle in transaction' => 100 },
            'WorkerB' => { 'active' => 5, 'idle in transaction' => 3 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 30,
          'payload' => {
            'WorkerA' => { 'idle in transaction' => 100 },
            'WorkerB' => { 'active' => 10, 'idle in transaction' => 3 }
          }
        },
        {
          'created_at' => Time.now.utc.to_i - 15,
          'payload' => {
            'WorkerA' => { 'idle in transaction' => 100 },
            'WorkerB' => { 'active' => 15, 'idle in transaction' => 3 }
          }
        }
      ]
    end

    let(:hash_key) { "gitlab:pg_stat_sampler:main:sidekiq:samples" }
    let(:input_samples) { samples }

    subject(:get_predominant_workers) { described_class.new(connection_name).get_predominant_workers }

    before do
      allow(Gitlab).to receive(:process_name).and_return('sidekiq')
      Gitlab::Redis::SharedState.with do |r|
        r.hset(hash_key, 'gitlabhq_test', ::Gitlab::Json.dump(input_samples))
      end
    end

    using RSpec::Parameterized::TableSyntax

    where(:samples, :expected) do
      ref(:samples_clear_winner)                     | { 'gitlabhq_test' => 'WorkerB' }
      ref(:samples_unclear_predominant)              | {}
      ref(:samples_insufficient)                     | {}
      ref(:samples_clear_winner_idle_in_transaction) | { 'gitlabhq_test' => 'WorkerA' }
    end

    with_them do
      it 'returns the expected predominant workers' do
        expect(get_predominant_workers).to eq(expected)
      end
    end
  end
end
