# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Components::Usages::Aggregators::Cursors::RollingWindow, :clean_gitlab_redis_shared_state,
  :freeze_time, feature_category: :pipeline_composition do
  let(:today) { Date.today }
  let(:yesterday) { today - 1.day }
  let(:thirty_days_ago) { today - 30.days }

  let(:initial_redis_window) { described_class::Window.new(thirty_days_ago - 1.day, yesterday - 1.day) }
  let(:default_window) { described_class::Window.new(thirty_days_ago, yesterday) }
  let(:next_window) { described_class::Window.new(thirty_days_ago + 1.day, today) }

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

  subject(:cursor) { described_class.new(redis_key, target_scope: target_scope) }

  before do
    Gitlab::Redis::SharedState.with do |redis|
      redis.set(redis_key, initial_redis_attributes.to_json)
    end
  end

  describe '.new' do
    context 'when cursor window end_date is older than yesterday' do
      it 'sets cursor window to default and resets last usage count' do
        expect(cursor.attributes).to eq({
          target_id: initial_redis_attributes[:target_id],
          window: default_window,
          last_used_by_project_id: 0,
          last_usage_count: 0
        })
      end
    end

    context 'when cursor window end_date is yesterday' do
      it 'does not change cursor attributes' do
        travel_to((initial_redis_window.end_date + 1.day).to_time)

        expect(cursor.attributes).to eq(initial_redis_attributes)
      end
    end

    context 'when cursor window end_date is today' do
      it 'does not change cursor attributes' do
        travel_to(initial_redis_window.end_date.to_time)

        expect(cursor.attributes).to eq(initial_redis_attributes)
      end
    end

    context 'when cursor window end_date is tomorrow' do
      it 'does not change cursor attributes' do
        travel_to((initial_redis_window.end_date - 1.day).to_time)

        expect(cursor.attributes).to eq(initial_redis_attributes)
      end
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
    end
  end

  describe '#advance' do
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
    end
  end
end
