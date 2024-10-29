# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::SidekiqLimits, feature_category: :scalability do
  let(:worker_name) { 'Chaos::SleepWorker' }

  describe '.limits_for' do
    context 'when worker name cannot be constantized' do
      let(:worker_name) { 'invalidworker' }

      it 'returns empty array' do
        expect(described_class.limits_for(worker_name)).to eq([])
      end
    end

    context 'when worker matches a rule selector' do
      let(:worker_name) { 'PipelineProcessWorker' }

      it 'returns limits' do
        limits = described_class.limits_for(worker_name)
        expect(limits.map(&:name)).to include(:main_db_duration_limit_per_worker, :ci_db_duration_limit_per_worker)
        expect(limits.map(&:threshold).uniq).to eq([3000])
      end
    end

    context 'when worker name is a generic worker' do
      it 'returns catchall limits' do
        limits = described_class.limits_for(worker_name)
        expect(limits.map(&:name)).to include(:main_db_duration_limit_per_worker, :ci_db_duration_limit_per_worker)
        expect(limits.map(&:threshold).uniq).to eq([1000])
      end
    end
  end
end
