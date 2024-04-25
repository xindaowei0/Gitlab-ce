# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::Partition, feature_category: :continuous_integration do
  let!(:ci_partition) { create(:ci_partition) }

  describe 'scopes' do
    describe '.current' do
      subject(:current) { described_class.current }

      context 'when no record is marked as current' do
        it { is_expected.to be_nil }
      end

      context 'when a record is marked as current' do
        let!(:current_partition) { create(:ci_partition, :current) }

        it 'returns the current record' do
          is_expected.to eq(current_partition)
        end
      end
    end
  end

  describe 'state machine' do
    context 'when transitioning from created to prepare' do
      it 'updates status to preparing' do
        ci_partition.prepare!

        expect(ci_partition).to be_preparing
      end
    end

    context 'when transitioning from prepare to prepare' do
      before do
        ci_partition.prepare!
      end

      it 'status remains prepare' do
        ci_partition.prepare!

        expect(ci_partition).to be_preparing
      end
    end
  end

  describe '#above_threshold?' do
    subject(:above_threshold) { ci_partition.above_threshold? }

    context 'when one of the partition is above the threshold' do
      before do
        stub_const("#{described_class}::MAX_PARTITION_SIZE", 1.byte)
        allow_next_instance_of(Gitlab::Database::Partitioning::MultipleNumericListPartition) do |partition|
          allow(partition).to receive(:values).and_return([ci_partition.id])
        end
      end

      it { is_expected.to eq(true) }
    end

    context 'when all partitions are below the threshold' do
      it { is_expected.to eq(false) }
    end
  end
end
