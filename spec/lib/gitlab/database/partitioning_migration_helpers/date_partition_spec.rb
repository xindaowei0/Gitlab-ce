# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::PartitioningMigrationHelpers::DatePartition, feature_category: :database, time_travel_to: '2025-01-01' do
  let(:table_name) { :_test_table }
  let(:strategy) { :monthly }
  let(:min_date) { Date.current }
  let(:max_date) { 1.month.from_now }

  subject(:date_partition) { described_class.new(table_name, strategy, min_date, max_date) }

  describe '#initial_partition_name' do
    subject(:initial_partition_name) { date_partition.initial_partition_name }

    context 'when using the daily strategy' do
      let(:strategy) { :daily }

      it 'returns the first partition name' do
        expect(initial_partition_name).to end_with('00000000')
      end
    end

    it 'returns the first partition name' do
      expect(initial_partition_name).to end_with('000000')
    end
  end

  describe '#partition_name' do
    subject(:partition_name) { date_partition.partition_name(min_date) }

    context 'when using the daily strategy' do
      let(:strategy) { :daily }

      it 'returns the partition name' do
        expect(partition_name).to end_with('20250101')
      end
    end

    it 'returns the partition name' do
      expect(partition_name).to end_with('202501')
    end
  end

  describe '#lower_bound' do
    subject(:lower_bound) { date_partition.lower_bound }

    context 'when using the daily strategy' do
      let(:strategy) { :daily }

      it 'returns the beginning of the first day' do
        expect(lower_bound).to eq(min_date)
      end
    end

    it 'returns the beginning of the first month' do
      expect(lower_bound).to eq(min_date)
    end
  end

  # describe '#upper_bound' do
  #   subject(:upper_bound) { date_partition.upper_bound }

  #   context 'when using the daily strategy' do
  #     let(:strategy) { :daily }

  #     it 'returns the following day' do
  #       expect(upper_bound).to eq(min_date.next_day)
  #     end
  #   end

  #   it 'returns the following month' do
  #     expect(upper_bound).to eq(min_date.next_month)
  #   end
  # end

  # describe '#next_date' do
  #   subject(:next_date) { date_partition.next_date }

  #   context 'when using the daily strategy' do
  #     let(:strategy) { :daily }

  #     it 'returns the following day' do
  #       expect(next_date).to eq(min_date.next_day)
  #     end
  #   end

  #   it 'returns the following month' do
  #     expect(next_date).to eq(min_date.next_month)
  #   end
  # end
end
