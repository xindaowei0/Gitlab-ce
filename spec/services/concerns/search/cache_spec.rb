# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Search::Cache, :clean_gitlab_redis_cache, feature_category: :global_search do
  let(:dummy_class) { Class.new { include Search::Cache } }
  let(:instance) { dummy_class.new }
  let(:redis) { instance_double(Redis) }
  let_it_be(:resource) { create(:user) }
  let(:action) { 'test' }
  let(:cache_key) { "search_user_#{resource.id}_#{action}" }

  before do
    allow(Gitlab::Redis::Cache).to receive(:with).and_yield(redis)
  end

  describe '#yield_with_cache' do
    context 'when cache is empty' do
      it 'yields the block and caches the result' do
        expect(redis).to receive(:get).with(cache_key).and_return(nil)
        expect(redis).to receive(:set).with(cache_key, anything, ex: Search::Cache::DEFAULT_EXPIRES_IN)

        result = instance.yield_with_cache(resource, action) { 'test_value' }
        expect(result).to eq('test_value')
      end
    end

    context 'when cache contains non-array value' do
      it 'returns the cached value without yielding' do
        cached_value = Gitlab::Json.generate({ type: 'scalar', data: 'cached_value' })
        expect(redis).to receive(:get).with(cache_key).and_return(cached_value)
        expect(redis).not_to receive(:set)

        result = instance.yield_with_cache(resource, action) { 'new_value' }
        expect(result).to eq('cached_value')
      end
    end

    context 'when cache contains array' do
      it 'returns the cached value without yielding' do
        cached_value = Gitlab::Json.generate({ type: 'array', data: [1, 2, 3] })
        expect(redis).to receive(:get).with(cache_key).and_return(cached_value)
        expect(redis).not_to receive(:set)

        result = instance.yield_with_cache(resource, action) { [5, 6, 7] }
        expect(result).to eq([1, 2, 3])
      end
    end

    context 'with custom expiration time' do
      it 'uses the provided expiration time' do
        custom_expires_in = 5.minutes
        expect(redis).to receive(:get).with(cache_key).and_return(nil)
        expect(redis).to receive(:set).with(cache_key, anything, ex: custom_expires_in)

        instance.yield_with_cache(resource, action, expires_in: custom_expires_in) { 'test_value' }
      end
    end
  end
end
