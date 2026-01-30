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

    it 'defines DRAIN_BATCH_SIZE as 1000' do
      expect(described_class::DRAIN_BATCH_SIZE).to eq(1000)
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
    end

    context 'when cache does not exist' do
      it 'does not create the cache' do
        cache.handle_ref_change(:branch_names, branch_ref, false)

        expect(cache.exist?(:branch_names)).to be false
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
            message: 'RebuildableSetCache',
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
            message: 'RebuildableSetCache',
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

    it 'marks cache as trusted after write' do
      expect(cache.trusted?(:branch_names)).to be false

      write_cache

      expect(cache.trusted?(:branch_names)).to be true
    end

    it 'acquires and releases rebuild lock' do
      expect(cache.rebuilding?(:branch_names)).to be false

      # Lock is released after write completes
      write_cache

      expect(cache.rebuilding?(:branch_names)).to be false
    end

    context 'with large value sets' do
      let(:large_value) { (1..1500).map { |i| "branch-#{i}" } }

      it 'handles values larger than 1000 items' do
        cache.write(:branch_names, large_value)

        expect(cache.read(:branch_names).size).to eq(1500)
      end
    end

    context 'when another rebuild is in progress' do
      before do
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.set(cache.rebuild_flag_key(:branch_names), '1')
        end
      end

      it 'skips the rebuild and returns the value' do
        expect(Gitlab::AppLogger).to receive(:info).with(
          hash_including(
            event: :rebuild_skipped,
            reason: 'another rebuild in progress'
          )
        )

        result = cache.write(:branch_names, %w[main feature])

        expect(result).to eq(%w[main feature])
        # Cache should not be updated
        expect(cache.exist?(:branch_names)).to be false
      end
    end

    context 'with pending events from concurrent updates' do
      it 'drains pre-existing events and includes them in cache' do
        # Simulate events that arrived before rebuild started
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.lpush(cache.pending_key(:branch_names), '+concurrent-branch')
          redis.lpush(cache.pending_key(:branch_names), '-main')
        end

        result = cache.write(:branch_names, %w[main feature])

        # main was in canonical but deleted by event
        # concurrent-branch was added by event
        expect(result).to contain_exactly('feature', 'concurrent-branch')
        expect(cache.read(:branch_names)).to contain_exactly('feature', 'concurrent-branch')
      end

      it 'handles events arriving during rebuild (post-drain)' do
        # We need to simulate events arriving between pre-drain and post-drain
        # This is tricky to test directly, but we can verify the mechanism works
        # by checking that post-drain events are applied

        call_count = 0
        allow(cache).to receive(:drain_pending_events).and_wrap_original do |method, *args|
          call_count += 1
          if call_count == 2
            # Simulate event arriving during MULTI/EXEC (between pre and post drain)
            Gitlab::Redis::RepositoryCache.with do |redis|
              redis.lpush(cache.pending_key(:branch_names), '+late-branch')
            end
          end
          method.call(*args)
        end

        result = cache.write(:branch_names, %w[main])

        expect(result).to contain_exactly('main', 'late-branch')
      end

      it 'correctly handles add then delete of same branch' do
        Gitlab::Redis::RepositoryCache.with do |redis|
          # Order matters: RPUSH adds to tail, RPOP removes from tail
          # So we push in order: add first, then delete
          redis.rpush(cache.pending_key(:branch_names), '+temp-branch')
          redis.rpush(cache.pending_key(:branch_names), '-temp-branch')
        end

        result = cache.write(:branch_names, %w[main])

        # temp-branch was added then deleted, so should not be in final result
        expect(result).to contain_exactly('main')
      end

      it 'correctly handles delete then add of same branch' do
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.rpush(cache.pending_key(:branch_names), '-existing')
          redis.rpush(cache.pending_key(:branch_names), '+existing')
        end

        result = cache.write(:branch_names, %w[main existing])

        # existing was deleted then re-added, so should be in final result
        expect(result).to contain_exactly('main', 'existing')
      end
    end

    context 'when Redis error occurs' do
      it 'marks cache as untrusted and re-raises' do
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.set(cache.trust_key(:branch_names), '1')
        end

        allow(Gitlab::Redis::RepositoryCache).to receive(:with).and_wrap_original do |original, &block|
          original.call do |redis|
            allow(redis).to receive(:multi).and_raise(::Redis::ConnectionError, 'Connection refused')
            block.call(redis)
          end
        end

        expect(Gitlab::AppLogger).to receive(:error).with(
          hash_including(
            event: :rebuild_failed,
            cache_key: :branch_names
          )
        )

        expect { write_cache }.to raise_error(::Redis::ConnectionError)

        expect(cache.trusted?(:branch_names)).to be false
      end
    end
  end

  describe '#fetch' do
    let(:block_value) { %w[main develop] }

    context 'when cache exists and is trusted' do
      before do
        cache.write(:branch_names, %w[cached_branch])
      end

      it 'returns cached value without calling the block' do
        expect { |b| cache.fetch(:branch_names, &b) }.not_to yield_control
        expect(cache.fetch(:branch_names) { block_value }).to contain_exactly('cached_branch')
      end

      it 'logs cache hit' do
        expect(Gitlab::AppLogger).to receive(:info).with(
          hash_including(
            event: :cache_hit,
            cache_key: :branch_names
          )
        )

        cache.fetch(:branch_names) { block_value }
      end
    end

    context 'when cache exists but is not trusted' do
      before do
        cache.write(:branch_names, %w[stale_branch])
        # Manually mark as untrusted
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.del(cache.trust_key(:branch_names))
        end
      end

      it 'calls the block and rebuilds the cache' do
        result = cache.fetch(:branch_names) { block_value }

        expect(result).to contain_exactly('main', 'develop')
        expect(cache.read(:branch_names)).to contain_exactly('main', 'develop')
      end

      it 'marks cache as trusted after rebuild' do
        expect(cache.trusted?(:branch_names)).to be false

        cache.fetch(:branch_names) { block_value }

        expect(cache.trusted?(:branch_names)).to be true
      end

      it 'logs cache miss with trust info' do
        expect(Gitlab::AppLogger).to receive(:info).with(
          hash_including(
            event: :cache_miss,
            cache_key: :branch_names,
            exists: true,
            trusted: false
          )
        ).ordered

        allow(Gitlab::AppLogger).to receive(:info)

        cache.fetch(:branch_names) { block_value }
      end
    end

    context 'when cache does not exist' do
      it 'calls the block and caches the result' do
        result = cache.fetch(:branch_names) { block_value }

        expect(result).to contain_exactly('main', 'develop')
        expect(cache.read(:branch_names)).to contain_exactly('main', 'develop')
      end

      it 'logs cache miss with exists info' do
        expect(Gitlab::AppLogger).to receive(:info).with(
          hash_including(
            event: :cache_miss,
            cache_key: :branch_names,
            exists: false,
            trusted: false
          )
        ).ordered

        allow(Gitlab::AppLogger).to receive(:info)

        cache.fetch(:branch_names) { block_value }
      end
    end
  end

  describe '#search' do
    context 'when cache exists and is trusted' do
      before do
        cache.write(:branch_names, %w[main feature/foo feature/bar develop])
      end

      it 'returns matching entries without calling the block' do
        expect { |b| cache.search(:branch_names, 'feature/*', &b) }.not_to yield_control

        results = cache.search(:branch_names, 'feature/*') { [] }.to_a
        expect(results).to contain_exactly('feature/foo', 'feature/bar')
      end
    end

    context 'when cache exists but is not trusted' do
      before do
        cache.write(:branch_names, %w[stale/branch])
        Gitlab::Redis::RepositoryCache.with do |redis|
          redis.del(cache.trust_key(:branch_names))
        end
      end

      it 'rebuilds cache from block before searching' do
        results = cache.search(:branch_names, 'feature/*') { %w[feature/new main] }.to_a

        expect(results).to contain_exactly('feature/new')
        expect(cache.read(:branch_names)).to contain_exactly('feature/new', 'main')
      end

      it 'marks cache as trusted after rebuild' do
        expect(cache.trusted?(:branch_names)).to be false

        cache.search(:branch_names, 'feature/*') { %w[feature/new] }.to_a

        expect(cache.trusted?(:branch_names)).to be true
      end
    end

    context 'when cache does not exist' do
      it 'populates cache from block before searching' do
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
