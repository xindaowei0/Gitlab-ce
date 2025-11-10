# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::RetentionPolicies::PipelineDeletionCutoffCache, :freeze_time, :clean_gitlab_redis_shared_state, feature_category: :continuous_integration do
  let_it_be_with_reload(:project) { create(:project, ci_delete_pipelines_in_seconds: 1.day.to_i) }
  let(:cutoff_cache) { described_class.new(project: project) }
  let(:base_time) { Time.current }

  let(:status_timestamps) do
    (Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES + ['other']).each_with_index.to_h do |status, index|
      [status, base_time - index.hours]
    end
  end

  describe '#write' do
    let(:values) { status_timestamps }

    context 'with valid values' do
      context 'when storing data' do
        it 'stores the timestamps as JSON in Redis with correct key and expiration' do
          Gitlab::Redis::SharedState.with do |redis|
            expect(redis).to receive(:set)
                               .with(anything, anything, ex: described_class::REDIS_KEY_TTL)
                               .and_call_original
          end

          expect(cutoff_cache.write(values: values)).to eq('OK')
        end

        it 'stores all status timestamps at once' do
          cutoff_cache.write(values: values)

          result = cutoff_cache.read

          Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES.each do |status|
            expect(result[status]).to eq(status_timestamps[status])
          end

          expect(result['other']).to eq(status_timestamps['other'])
        end
      end

      context 'when replacing existing data' do
        let(:values) do
          {
            'success' => 10.hours.ago,
            'failed' => 11.hours.ago
          }
        end

        let(:new_values) { status_timestamps }

        before do
          cutoff_cache.write(values: values)
        end

        it 'replaces all existing data when writing new values', :aggregate_failures do
          expect(cutoff_cache.read.keys).to contain_exactly('success', 'failed')

          cutoff_cache.write(values: new_values)
          result = cutoff_cache.read
          expect(result.keys).to contain_exactly(*Ci::Pipeline::COMPLETED_WITH_MANUAL_STATUSES, 'other')
          expect(result).to eq(new_values)
        end
      end

      context 'when handling partial updates' do
        let(:values) { status_timestamps.slice('success', 'failed') }

        before do
          cutoff_cache.write(values: values)
        end

        it 'stores only the provided status timestamps' do
          result = cutoff_cache.read

          expect(result.keys).to contain_exactly('success', 'failed')
          expect(result['success']).to eq(status_timestamps['success'])
          expect(result['failed']).to eq(status_timestamps['failed'])
        end
      end
    end

    context 'with invalid values' do
      context 'with partial invalid values' do
        let(:values) do
          {
            'success' => base_time,
            'failed' => 'invalid',
            'canceled' => nil,
            'skipped' => 123,
            'manual' => base_time
          }
        end

        it 'filters out non-Time values' do
          cutoff_cache.write(values: values)

          result = cutoff_cache.read
          expect(result.keys).to contain_exactly('success', 'manual')
        end
      end

      context 'with only invalid values' do
        let(:values) do
          {
            'success' => 'invalid',
            'failed' => nil
          }
        end

        it 'returns nil for empty hash after filtering' do
          expect(cutoff_cache.write(values: values)).to be_nil
          expect(cutoff_cache.read).to eq({})
        end
      end
    end

    context 'with empty hash' do
      it 'returns nil and does not store anything' do
        expect(cutoff_cache.write(values: {})).to be_nil
        expect(cutoff_cache.read).to eq({})
      end
    end

    context 'when ci_delete_pipelines_in_seconds is empty for a project' do
      before do
        project.update!(ci_delete_pipelines_in_seconds: nil)
      end

      it 'does not store anything' do
        expect(cutoff_cache.write(values: values)).to be_nil
        expect(cutoff_cache.read).to eq({})
      end
    end
  end

  describe '#read' do
    subject(:read) { cutoff_cache.read }

    context 'when redis has values for project' do
      before do
        cutoff_cache.write(values: status_timestamps)
      end

      it 'returns all cached timestamps as Time objects' do
        is_expected.to eq(status_timestamps)
      end

      it 'returns timestamps in UTC' do
        expect(read.values).to all(satisfy { |t| t.zone == 'UTC' })
      end
    end

    context 'when redis does not have values for the project' do
      before do
        cutoff_cache.clear
      end

      it { is_expected.to eq({}) }
    end

    context 'when redis contains invalid JSON' do
      before do
        Gitlab::Redis::SharedState.with do |redis|
          redis.set(cutoff_cache.send(:key), 'invalid json{', ex: described_class::REDIS_KEY_TTL)
        end
      end

      it { is_expected.to eq({}) }
    end

    context 'when ci_delete_pipelines_in_seconds is empty for a project' do
      before do
        project.update!(ci_delete_pipelines_in_seconds: nil)
      end

      it { is_expected.to eq({}) }
    end
  end

  describe '#clear' do
    subject(:clear) { cutoff_cache.clear }

    context 'when key exists with data' do
      before do
        cutoff_cache.write(values: status_timestamps)
      end

      it 'removes all data from Redis' do
        expect(cutoff_cache.read).not_to be_empty

        clear

        expect(cutoff_cache.read).to eq({})
      end

      it 'removes the key entirely from Redis' do
        clear

        Gitlab::Redis::SharedState.with do |redis|
          expect(redis.exists?(cutoff_cache.send(:key))).to be_falsey
        end
      end
    end

    context 'when key does not exist' do
      it { expect { clear }.not_to raise_error }
    end
  end

  context 'when project retention config changes' do
    let(:new_value) { 14.days.to_i }

    before do
      cutoff_cache.write(values: status_timestamps)
    end

    it 'invalidates the old key and all its values' do
      expect(cutoff_cache.read).not_to be_empty

      project.update!(ci_delete_pipelines_in_seconds: new_value)

      expect(cutoff_cache.read).to eq({})
    end
  end

  context 'with multiple projects' do
    let_it_be(:project2, freeze: true) { create(:project, ci_delete_pipelines_in_seconds: 7.days.to_i) }
    let(:cutoff_cache2) { described_class.new(project: project2) }

    let(:project1_values) { status_timestamps }

    let(:project2_values) { status_timestamps.transform_values { |timestamp| timestamp - 1.day } }

    before do
      cutoff_cache.write(values: project1_values)
      cutoff_cache2.write(values: project2_values)
    end

    it 'handles multiple projects correctly without data collision', :aggregate_failures do
      project1_data = cutoff_cache.read
      project2_data = cutoff_cache2.read

      expect(project1_data).to eq(project1_values)
      expect(project2_data).to eq(project2_values)
      expect(project1_data).not_to eq(project2_data)
    end
  end
end
