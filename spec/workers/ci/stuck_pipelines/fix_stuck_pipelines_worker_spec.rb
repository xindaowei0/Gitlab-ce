# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::StuckPipelines::FixStuckPipelinesWorker, feature_category: :continuous_integration do
  let(:worker) { described_class.new }

  it 'has the correct queue namespace' do
    expect(described_class.queue_namespace).to eq('cronjob')
  end

  it 'has the correct feature category' do
    expect(described_class.get_feature_category).to eq(:continuous_integration)
  end

  it 'is idempotent' do
    expect(described_class.idempotent?).to be_truthy
  end

  it 'includes ExclusiveLeaseGuard' do
    expect(described_class.ancestors).to include(ExclusiveLeaseGuard)
  end

  describe '#perform' do
    let(:service_result) { { stuck_pipelines_fixed: 5 } }

    before do
      allow_next_instance_of(Ci::StuckPipelines::FixStuckPipelinesService) do |service|
        allow(service).to receive(:execute).and_return(service_result)
      end
    end

    it 'calls the FixStuckPipelinesService' do
      expect_next_instance_of(Ci::StuckPipelines::FixStuckPipelinesService) do |service|
        expect(service).to receive(:execute).and_return(service_result)
      end

      worker.perform
    end

    it 'logs the number of stuck pipelines fixed' do
      expect(worker).to receive(:log_extra_metadata_on_done).with(:stuck_pipelines_fixed, 5)

      worker.perform
    end

    context 'when lease cannot be obtained' do
      before do
        allow(worker).to receive(:try_obtain_lease)
      end

      it 'does not call the service' do
        expect(Ci::StuckPipelines::FixStuckPipelinesService).not_to receive(:new)

        worker.perform
      end
    end

    context 'when lease is obtained' do
      it 'calls the service and logs metadata' do
        expect_next_instance_of(Ci::StuckPipelines::FixStuckPipelinesService) do |service|
          expect(service).to receive(:execute).and_return(service_result)
        end
        expect(worker).to receive(:log_extra_metadata_on_done).with(:stuck_pipelines_fixed, 5)

        worker.perform
      end
    end
  end

  describe '#lease_timeout' do
    it 'returns 30 minutes' do
      expect(worker.send(:lease_timeout)).to eq(30.minutes)
    end
  end
end
