# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Repositories::RebuildableSetCache, :clean_gitlab_redis_repository_cache, feature_category: :source_code_management do
  let_it_be(:project) { create(:project) }
  let(:repository) { project.repository }
  let(:namespace) { "#{repository.full_path}:#{project.id}" }
  let(:cache) { described_class.new(repository) }

  describe 'TTL constants' do
    it 'defines PENDING_EVENT_TTL as 1 hour' do
      expect(described_class::PENDING_EVENT_TTL).to eq(1.hour)
    end

    it 'defines REBUILD_FLAG_TTL as 10 minutes' do
      expect(described_class::REBUILD_FLAG_TTL).to eq(10.minutes)
    end

    it 'defines TRUST_TTL as 1 hour' do
      expect(described_class::TRUST_TTL).to eq(1.hour)
    end
  end

  describe '#cache_key' do
    subject { cache.cache_key(:foo) }

    it 'includes the namespace' do
      is_expected.to eq("cache:gitlab:foo:#{namespace}:set")
    end
  end

  describe '#pending_key' do
    it 'returns the pending queue key' do
      expect(cache.pending_key(:branch_names))
        .to eq("cache:gitlab:branch_names_pending:#{namespace}:set")
    end
  end

  describe '#rebuild_flag_key' do
    it 'returns the rebuild flag key' do
      expect(cache.rebuild_flag_key(:branch_names))
        .to eq("cache:gitlab:branch_names_rebuild:#{namespace}:set")
    end
  end

  describe '#trust_key' do
    it 'returns the trust flag key' do
      expect(cache.trust_key(:branch_names))
        .to eq("cache:gitlab:branch_names_trusted:#{namespace}:set")
    end
  end

  describe '#trusted?' do
    context 'when trust flag is set' do
      before do
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.set(cache.trust_key(:branch_names), "1")
        end
      end

      it 'returns true' do
        expect(cache.trusted?(:branch_names)).to be true
      end
    end

    context 'when trust flag is not set' do
      it 'returns false' do
        expect(cache.trusted?(:branch_names)).to be false
      end
    end

    context 'when Redis error occurs' do
      before do
        allow(Gitlab::Redis::RepositoryCache).to receive(:with)
          .and_raise(::Redis::ConnectionError)
      end

      it 'returns false' do
        expect(cache.trusted?(:branch_names)).to be false
      end
    end
  end

  describe '#rebuilding?' do
    context 'when rebuild flag is set' do
      before do
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.set(cache.rebuild_flag_key(:branch_names), "1")
        end
      end

      it 'returns true' do
        expect(cache.rebuilding?(:branch_names)).to be true
      end
    end

    context 'when rebuild flag is not set' do
      it 'returns false' do
        expect(cache.rebuilding?(:branch_names)).to be false
      end
    end

    context 'when Redis error occurs' do
      before do
        allow(Gitlab::Redis::RepositoryCache).to receive(:with)
          .and_raise(::Redis::ConnectionError)
      end

      it 'raises an error' do
        expect { cache.rebuilding?(:branch_names) }.to raise_error(::Redis::ConnectionError)
      end
    end
  end

  describe '#handle_ref_change' do
    let(:branch_ref) { 'refs/heads/feature-branch' }

    context 'when cache exists and no rebuild in progress' do
      before do
        cache.write(:branch_names, %w[main develop])
      end

      it 'adds a new branch to the cache' do
        cache.handle_ref_change(:branch_names, branch_ref, false)

        expect(cache.read(:branch_names)).to contain_exactly('main', 'develop', 'feature-branch')
      end

      it 'removes a deleted branch from the cache' do
        cache.write(:branch_names, %w[main develop feature-branch])

        cache.handle_ref_change(:branch_names, branch_ref, true)

        expect(cache.read(:branch_names)).to contain_exactly('main', 'develop')
      end

      it 'handles branch names with slashes' do
        cache.handle_ref_change(:branch_names, 'refs/heads/feature/foo/bar', false)

        expect(cache.read(:branch_names)).to include('feature/foo/bar')
      end

      it 'does not add duplicate values' do
        cache.handle_ref_change(:branch_names, 'refs/heads/main', false)

        expect(cache.read(:branch_names)).to contain_exactly('main', 'develop')
      end

      it 'preserves cache expiry on add' do
        original_ttl = cache.ttl(:branch_names)

        cache.handle_ref_change(:branch_names, branch_ref, false)

        expect(cache.ttl(:branch_names)).to be_within(2).of(original_ttl)
      end

      it 'preserves cache expiry on delete' do
        original_ttl = cache.ttl(:branch_names)

        cache.handle_ref_change(:branch_names, 'refs/heads/main', true)

        expect(cache.ttl(:branch_names)).to be_within(2).of(original_ttl)
      end

      it 'does not add pending events' do
        cache.handle_ref_change(:branch_names, branch_ref, false)

        pending_events = Gitlab::Redis::RepositoryCache.with do |redis|
          redis.lrange(cache.pending_key(:branch_names), 0, -1)
        end

        expect(pending_events).to be_empty
      end

      it 'does nothing when removing non-existent value' do
        cache.handle_ref_change(:branch_names, 'refs/heads/non-existent', true)

        expect(cache.read(:branch_names)).to contain_exactly('main', 'develop')
      end
    end

    context 'with multiple sequential updates' do
      before do
        cache.write(:branch_names, ['main'])
      end

      it 'handles multiple additions correctly' do
        values_to_add = %w[branch1 branch2 branch3 branch4 branch5]

        values_to_add.each do |branch_name|
          cache.handle_ref_change(:branch_names, "refs/heads/#{branch_name}", false)
        end

        final_values = cache.read(:branch_names)
        expect(final_values).to include('main')
        values_to_add.each do |branch_name|
          expect(final_values).to include(branch_name)
        end
        expect(final_values.size).to eq(6)
      end

      it 'handles mixed add and remove operations' do
        cache.write(:branch_names, %w[main develop feature])

        cache.handle_ref_change(:branch_names, 'refs/heads/new-branch', false)
        cache.handle_ref_change(:branch_names, 'refs/heads/develop', true)
        cache.handle_ref_change(:branch_names, 'refs/heads/another-branch', false)

        expect(cache.read(:branch_names)).to contain_exactly('main', 'feature', 'new-branch', 'another-branch')
      end
    end

    context 'when cache does not exist' do
      it 'does not create the cache' do
        cache.handle_ref_change(:branch_names, branch_ref, false)

        expect(cache.exist?(:branch_names)).to be false
      end
    end

    context 'when rebuild is in progress but cache does not exist' do
      before do
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.set(cache.rebuild_flag_key(:branch_names), '1', ex: 60)
          redis.del(cache.cache_key(:branch_names))
        end
      end

      it 'does not create cache key' do
        cache.handle_ref_change(:branch_names, 'refs/heads/feature', false)

        expect(cache.exist?(:branch_names)).to be false
      end

      it 'still queues event to pending list' do
        cache.handle_ref_change(:branch_names, 'refs/heads/feature', false)

        pending_events = Gitlab::Redis::RepositoryCache.with do |redis|
          redis.lrange(cache.pending_key(:branch_names), 0, -1)
        end

        expect(pending_events).to contain_exactly('+feature')
      end

      it 'queues deletion event even when cache does not exist' do
        cache.handle_ref_change(:branch_names, 'refs/heads/old-branch', true)

        pending_events = Gitlab::Redis::RepositoryCache.with do |redis|
          redis.lrange(cache.pending_key(:branch_names), 0, -1)
        end

        expect(pending_events).to contain_exactly('-old-branch')
      end

      it 'applies queued events when rebuild completes' do
        cache.handle_ref_change(:branch_names, 'refs/heads/feature-1', false)
        cache.handle_ref_change(:branch_names, 'refs/heads/feature-2', false)

        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.del(cache.rebuild_flag_key(:branch_names))
        end

        result = cache.write(:branch_names, %w[main develop])

        expect(result).to contain_exactly('main', 'develop', 'feature-1', 'feature-2')
      end
    end

    context 'when rebuild is in progress' do
      before do
        cache.write(:branch_names, %w[main])
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.set(cache.rebuild_flag_key(:branch_names), "1")
        end
      end

      it 'updates the cache and enqueues event' do
        cache.handle_ref_change(:branch_names, branch_ref, false)

        # Cache is updated immediately
        expect(cache.read(:branch_names)).to contain_exactly('main', 'feature-branch')

        # Event is enqueued for rebuild reconciliation
        Gitlab::Redis::RepositoryCache.with do |redis|
          events = redis.lrange(cache.pending_key(:branch_names), 0, -1)
          expect(events).to contain_exactly('+feature-branch')
        end
      end

      it 'enqueues delete events with minus prefix' do
        cache.write(:branch_names, %w[main feature-branch])

        cache.handle_ref_change(:branch_names, branch_ref, true)

        expect(cache.read(:branch_names)).to contain_exactly('main')

        Gitlab::Redis::RepositoryCache.with do |redis|
          events = redis.lrange(cache.pending_key(:branch_names), 0, -1)
          expect(events).to contain_exactly('-feature-branch')
        end
      end

      it 'sets TTL on pending queue' do
        cache.handle_ref_change(:branch_names, branch_ref, false)

        Gitlab::Redis::RepositoryCache.with do |redis|
          ttl = redis.ttl(cache.pending_key(:branch_names))
          expect(ttl).to be_within(10).of(1.hour.to_i)
        end
      end

      it 'accumulates multiple events in order' do
        cache.handle_ref_change(:branch_names, 'refs/heads/branch-1', false)
        cache.handle_ref_change(:branch_names, 'refs/heads/branch-2', false)
        cache.handle_ref_change(:branch_names, 'refs/heads/branch-1', true)

        Gitlab::Redis::RepositoryCache.with do |redis|
          # LPUSH adds to head, so order is reversed when reading
          events = redis.lrange(cache.pending_key(:branch_names), 0, -1)
          expect(events).to eq(['-branch-1', '+branch-2', '+branch-1'])
        end
      end
    end

    context 'when Redis error occurs during simple_update' do
      before do
        cache.write(:branch_names, %w[main])

        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.set(cache.trust_key(:branch_names), '1')
        end
      end

      it 'marks cache as untrusted and logs error' do
        allow(Gitlab::Redis::RepositoryCache).to receive(:with).and_wrap_original do |original, &block|
          original.call do |redis|
            allow(redis).to receive(:sadd).and_raise(::Redis::ConnectionError, 'Connection refused')
            block.call(redis)
          end
        end

        expect(Gitlab::AppLogger).to receive(:error).with(
          hash_including(
            message: 'RebuildableSetCache error',
            event: :simple_update_failed,
            cache_key: :branch_names
          )
        )

        expect(cache.trusted?(:branch_names)).to be true

        expect { cache.handle_ref_change(:branch_names, branch_ref, false) }.to raise_error(::Redis::ConnectionError)

        expect(cache.trusted?(:branch_names)).to be false
      end
    end

    context 'when Redis error occurs during dual_write' do
      before do
        cache.write(:branch_names, %w[main])
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.set(cache.rebuild_flag_key(:branch_names), "1")
          redis.set(cache.trust_key(:branch_names), '1')
        end
      end

      it 'marks cache as untrusted and logs error' do
        allow(Gitlab::Redis::RepositoryCache).to receive(:with).and_wrap_original do |original, &block|
          original.call do |redis|
            allow(redis).to receive(:pipelined).and_raise(::Redis::ConnectionError, 'Connection refused')
            block.call(redis)
          end
        end

        expect(Gitlab::AppLogger).to receive(:error).with(
          hash_including(
            message: 'RebuildableSetCache error',
            event: :dual_write_failed,
            cache_key: :branch_names
          )
        )

        expect(cache.trusted?(:branch_names)).to be true

        expect { cache.handle_ref_change(:branch_names, branch_ref, false) }.to raise_error(::Redis::ConnectionError)

        expect(cache.trusted?(:branch_names)).to be false
      end
    end
  end

  describe '#write' do
    subject(:write_cache) { cache.write(:branch_names, %w[main feature]) }

    it 'writes the values to the cache' do
      write_cache

      expect(cache.read(:branch_names)).to contain_exactly('main', 'feature')
    end

    it 'sets expiration on the cache key' do
      write_cache

      expect(cache.ttl(:branch_names)).to be_within(10).of(2.weeks.to_i)
    end

    context 'with large value sets' do
      let(:large_value) { (1..1500).map { |i| "branch-#{i}" } }

      it 'handles values larger than 1000 items' do
        cache.write(:branch_names, large_value)

        expect(cache.read(:branch_names).size).to eq(1500)
      end
    end
  end

  describe '#fetch' do
    let(:block_value) { %w[main develop] }

    context 'when cache exists' do
      before do
        cache.write(:branch_names, %w[cached_branch])
      end

      it 'returns cached value without calling the block' do
        expect { |b| cache.fetch(:branch_names, &b) }.not_to yield_control
        expect(cache.fetch(:branch_names) { block_value }).to contain_exactly('cached_branch')
      end
    end

    context 'when cache does not exist' do
      it 'calls the block and caches the result' do
        result = cache.fetch(:branch_names) { block_value }

        expect(result).to contain_exactly('main', 'develop')
        expect(cache.read(:branch_names)).to contain_exactly('main', 'develop')
      end

      it 'logs the cache miss' do
        expect(Gitlab::AppLogger).to receive(:info).with(
          hash_including(
            message: 'RebuildableSetCache cache miss',
            cache_key: :branch_names
          )
        )

        cache.fetch(:branch_names) { block_value }
      end
    end
  end

  describe '#search' do
    before do
      cache.write(:branch_names, %w[main feature/foo feature/bar develop])
    end

    it 'returns matching entries' do
      results = cache.search(:branch_names, 'feature/*') { [] }.to_a

      expect(results).to contain_exactly('feature/foo', 'feature/bar')
    end

    context 'when cache does not exist' do
      it 'populates cache from block before searching' do
        cache.expire(:branch_names)

        results = cache.search(:branch_names, 'feat*') { %w[feat-1 feat-2 other] }.to_a

        expect(results).to contain_exactly('feat-1', 'feat-2')
      end
    end
  end

  describe '#expire' do
    before do
      cache.write(:branch_names, %w[main])
      cache.write(:tag_names, %w[v1.0])
    end

    it 'removes the specified keys' do
      cache.expire(:branch_names)

      expect(cache.exist?(:branch_names)).to be false
      expect(cache.exist?(:tag_names)).to be true
    end

    it 'can expire multiple keys' do
      cache.expire(:branch_names, :tag_names)

      expect(cache.exist?(:branch_names)).to be false
      expect(cache.exist?(:tag_names)).to be false
    end
  end

  describe 'with extra_namespace' do
    let(:cache) { described_class.new(repository, extra_namespace: 'extra') }

    it 'includes extra namespace in cache key' do
      expect(cache.cache_key(:foo)).to eq("cache:gitlab:foo:#{namespace}:extra:set")
    end
  end

  describe 'with custom expires_in' do
    let(:cache) { described_class.new(repository, expires_in: 1.hour) }

    it 'uses custom expiration' do
      cache.write(:branch_names, %w[main])

      expect(cache.ttl(:branch_names)).to be_within(10).of(1.hour.to_i)
    end
  end
end
