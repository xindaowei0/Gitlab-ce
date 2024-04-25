# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::PartitioningWorker, feature_category: :continuous_integration do
  let!(:ci_partition) { create(:ci_partition, :current) }

  describe '#perform' do
    subject(:execute_worker) { described_class.new.perform }

    context 'when ci_partitioning_automation is disabled' do
      before do
        stub_feature_flags(ci_partitioning_automation: false)
      end

      it 'does not create a new record' do
        expect { execute_worker }.not_to change { Ci::Partition.count }
      end
    end

    context 'when current partition is above the threshold' do
      before do
        allow(Ci::Partition).to receive_message_chain(:current, :above_threshold?).and_return(true)
      end

      it 'creates a new record' do
        expect { execute_worker }.to change { Ci::Partition.count }.by(1)
      end
    end

    context 'when current partition is below the threshold' do
      it 'does not create a new record' do
        expect { execute_worker }.not_to change { Ci::Partition.count }
      end
    end

    it_behaves_like 'an idempotent worker' do
      before do
        allow(Ci::Partition).to receive_message_chain(:current, :above_threshold?).and_return(true)
      end

      it 'creates new record' do
        expect { execute_worker }.to change { Ci::Partition.count }.by(1)
      end
    end
  end
end
