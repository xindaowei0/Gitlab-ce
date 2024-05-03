# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Components::Usages::Aggregators::Cursors::Base, :clean_gitlab_redis_shared_state,
  feature_category: :pipeline_composition do
  let(:initial_redis_window) { described_class::Window.new(Date.parse('2024-01-01'), Date.parse('2024-01-07')) }
  let(:default_window) { described_class::Window.new(Date.parse('2024-01-08'), Date.parse('2024-01-14')) }
  let(:next_window) { described_class::Window.new(Date.parse('2024-01-15'), Date.parse('2024-01-21')) }

  let(:cursor_class) do
    Class.new(described_class) do
      def default_window
        self.class::Window.new(Date.parse('2024-01-08'), Date.parse('2024-01-14')) # default_window
      end

      def next_window
        self.class::Window.new(Date.parse('2024-01-15'), Date.parse('2024-01-21')) # next_window
      end
    end
  end

  let(:redis_key) { 'my_redis_key:cursor' }
  let(:target_scope) { class_double(Ci::Catalog::Resource, maximum: max_target_id) }
  let(:max_target_id) { initial_redis_attributes[:target_id] }

  let(:initial_redis_attributes) do
    {
      target_id: 1,
      window: initial_redis_window,
      last_used_by_project_id: 100,
      last_usage_count: 10
    }
  end

  subject(:cursor) { cursor_class.new(redis_key, target_scope: target_scope) }

  before do
    Gitlab::Redis::SharedState.with do |redis|
      redis.set(redis_key, initial_redis_attributes.to_json)
    end
  end

  describe '.new' do
    it 'fetches and parses the attributes from Redis' do
      expect(cursor.attributes).to eq(initial_redis_attributes)
    end

    context 'when cursor does not exist in Redis' do
      before do
        Gitlab::Redis::SharedState.with do |redis|
          redis.del(redis_key)
        end
      end

      it 'sets cursor attributes to their default values' do
        expect(cursor.attributes).to eq({
          target_id: 0,
          window: default_window,
          last_used_by_project_id: 0,
          last_usage_count: 0
        })
      end

      context 'when `default_window` is not implemented' do
        let(:cursor_class) do
          Class.new(described_class) do
            def next_window
              self.class::Window.new(Date.parse('2024-01-15'), Date.parse('2024-01-21'))
            end
          end
        end

        it 'raises NotImplementedError' do
          expect { cursor }.to raise_error(NotImplementedError)
        end
      end
    end
  end

  describe '#target_id=(target_id)' do
    context 'when new target_id is different from cursor target_id' do
      it 'sets new target_id and resets last usage count' do
        cursor.target_id = initial_redis_attributes[:target_id] + 1

        expect(cursor.attributes).to eq({
          target_id: initial_redis_attributes[:target_id] + 1,
          window: initial_redis_attributes[:window],
          last_used_by_project_id: 0,
          last_usage_count: 0
        })
      end
    end

    context 'when new target_id is the same as cursor target_id' do
      it 'does not change cursor attributes' do
        expect(cursor.attributes).to eq(initial_redis_attributes)
      end
    end
  end

  describe '#advance' do
    context 'when cursor target_id is less than max_target_id' do
      let(:max_target_id) { initial_redis_attributes[:target_id] + 100 }

      it 'increments cursor target_id and resets last usage count' do
        cursor.advance

        expect(cursor.attributes).to eq({
          target_id: initial_redis_attributes[:target_id] + 1,
          window: initial_redis_attributes[:window],
          last_used_by_project_id: 0,
          last_usage_count: 0
        })
      end
    end

    context 'when cursor target_id is equal to or greater than max_target_id' do
      it 'resets cursor target_id, resets last usage count, and sets window to next window' do
        cursor.advance

        expect(cursor.attributes).to eq({
          target_id: 0,
          window: next_window,
          last_used_by_project_id: 0,
          last_usage_count: 0
        })
      end

      context 'when `next_window` is not implemented' do
        let(:cursor_class) do
          Class.new(described_class) do
            def default_window
              self.class::Window.new(Date.parse('2024-01-08'), Date.parse('2024-01-14'))
            end
          end
        end

        it 'raises NotImplementedError' do
          expect { cursor.advance }.to raise_error(NotImplementedError)
        end
      end
    end
  end

  describe '#data_ready?', :freeze_time do
    subject { cursor.data_ready? }

    context 'when cursor window end_date is yesterday' do
      it 'returns true' do
        travel_to((initial_redis_window.end_date + 1.day).to_time)

        is_expected.to eq(true)
      end
    end

    context 'when cursor window end_date is today' do
      it 'returns false' do
        travel_to(initial_redis_window.end_date.to_time)

        is_expected.to eq(false)
      end
    end

    context 'when cursor window end_date is tomorrow' do
      it 'returns false' do
        travel_to((initial_redis_window.end_date - 1.day).to_time)

        is_expected.to eq(false)
      end
    end
  end

  describe '#changed?' do
    subject { cursor.changed? }

    it { is_expected.to eq(false) }

    context 'when cursor target_id is updated' do
      it 'returns true' do
        cursor.target_id += 1

        is_expected.to eq(true)
      end
    end

    context 'when cursor last_used_by_project_id is updated' do
      it 'returns true' do
        cursor.last_used_by_project_id += 1

        is_expected.to eq(true)
      end
    end

    context 'when cursor last_usage_count is updated' do
      it 'returns true' do
        cursor.last_usage_count += 1

        is_expected.to eq(true)
      end
    end
  end

  describe '#max_target_id' do
    let(:target_scope) { Ci::Catalog::Resource }

    before_all do
      create(:ci_catalog_resource, id: 123)
      create(:ci_catalog_resource, id: 100)
    end

    it 'returns maximum ID of the target scope' do
      expect(cursor.max_target_id).to eq(123)
    end
  end

  describe '#save!' do
    it 'saves cursor attributes to Redis as JSON' do
      cursor.target_id = 11
      cursor.last_used_by_project_id = 33
      cursor.last_usage_count = 22
      cursor.save!

      data = Gitlab::Redis::SharedState.with { |redis| redis.get(redis_key) }

      expect(data).to eq('{"target_id":11,"window":{"start_date":"2024-01-01","end_date":"2024-01-07"},' \
                         '"last_used_by_project_id":33,"last_usage_count":22}')
    end
  end
end
