# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::Partitions::CreateService, feature_category: :ci_scaling do
  let_it_be(:ci_partition) { create(:ci_partition, :current) }
  let(:service) { described_class.new(ci_partition) }

  describe '.execute' do
    subject(:execute_service) { service.execute }

    shared_examples 'ci_partition not created' do
      it 'does not create the next ci_partition', :aggregate_failures do
        expect(Ci::Partition).not_to receive(:create_next!)

        expect { execute_service }.not_to change { Ci::Partition.count }
      end
    end

    context 'when ci_partition is nil' do
      let(:ci_partition) { nil }

      it_behaves_like 'ci_partition not created'
    end

    context 'when all conditions are satistied' do
      before do
        allow(service).to receive(:should_create_next?).and_return(true)
      end

      it 'creates the next ci_partition' do
        expect { execute_service }.to change { Ci::Partition.count }.by(1)
      end
    end

    context 'when database_partition sizes are not above the threshold' do
      it_behaves_like 'ci_partition not created'
    end

    context 'when database_partition sizes are above the threshold' do
      before do
        stub_application_setting(ci_partitions_size_limit: 1.byte)
      end

      context 'when no more headroom available' do
        before do
          stub_const("#{described_class}::HEADROOM_PARTITIONS", 1)
          create(:ci_partition)
        end

        it_behaves_like 'ci_partition not created'
      end
    end

    context 'with default partition threshold' do
      it 'uses partition threshold' do
        expect(ci_partition)
          .to receive(:above_threshold?)
          .and_call_original

        expect { execute_service }.not_to change { Ci::Partition.count }
      end
    end

    describe 'time-based partition creation' do
      before do
        stub_application_setting(ci_partitions_creation_strategy: 'time')
        stub_application_setting(ci_partitions_time_window: '1 month')
        ci_partition.update!(current_from: 2.months.ago)
      end

      it 'creates next partition when time window has elapsed' do
        expect { execute_service }.to change { Ci::Partition.count }.by(1)
      end

      it 'does not create partition when time window has not elapsed' do
        ci_partition.update!(current_from: 1.week.ago)
        expect { execute_service }.not_to change { Ci::Partition.count }
      end

      it 'respects headroom limit even with time-based strategy' do
        stub_const("#{described_class}::HEADROOM_PARTITIONS", 1)
        create(:ci_partition)
        expect { execute_service }.not_to change { Ci::Partition.count }
      end
    end
  end

  describe '#should_create_based_on_strategy?' do
    context 'when strategy is "time"' do
      before do
        stub_application_setting(ci_partitions_creation_strategy: 'time')
      end

      it 'calls partition.should_create_based_on_time?' do
        expect(ci_partition).to receive(:should_create_based_on_time?).and_return(true)
        service.send(:should_create_based_on_strategy?)
      end

      it 'returns true when time-based check passes' do
        allow(ci_partition).to receive(:should_create_based_on_time?).and_return(true)
        expect(service.send(:should_create_based_on_strategy?)).to be(true)
      end

      it 'returns false when time-based check fails' do
        allow(ci_partition).to receive(:should_create_based_on_time?).and_return(false)
        expect(service.send(:should_create_based_on_strategy?)).to be(false)
      end
    end

    context 'when strategy is "size"' do
      before do
        stub_application_setting(ci_partitions_creation_strategy: 'size')
      end

      it 'calls partition.above_threshold?' do
        expect(ci_partition).to receive(:above_threshold?).and_return(false)
        service.send(:should_create_based_on_strategy?)
      end

      it 'returns true when size-based check passes' do
        allow(ci_partition).to receive(:above_threshold?).and_return(true)
        expect(service.send(:should_create_based_on_strategy?)).to be(true)
      end

      it 'returns false when size-based check fails' do
        allow(ci_partition).to receive(:above_threshold?).and_return(false)
        expect(service.send(:should_create_based_on_strategy?)).to be(false)
      end
    end

    context 'when strategy is invalid or unset' do
      before do
        stub_application_setting(ci_partitions_creation_strategy: 'invalid')
      end

      it 'defaults to size-based strategy' do
        expect(ci_partition).to receive(:above_threshold?).and_return(false)
        expect(service.send(:should_create_based_on_strategy?)).to be(false)
      end
    end
  end
end
