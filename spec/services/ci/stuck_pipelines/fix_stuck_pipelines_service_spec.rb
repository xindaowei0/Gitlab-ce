# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::StuckPipelines::FixStuckPipelinesService, feature_category: :continuous_integration do
  let(:service) { described_class.new }

  describe '#execute' do
    context 'when there are no stuck pipelines' do
      before do
        relation = double('ActiveRecord::Relation')
        allow(relation).to receive(:limit).and_return([])
        allow(service).to receive(:find_stuck_pipelines).and_return(relation)
      end

      it 'returns zero fixed pipelines' do
        result = service.execute

        expect(result[:stuck_pipelines_fixed]).to eq(0)
      end
    end

    context 'when there are stuck pipelines' do
      let(:stuck_pipeline) { instance_double(Ci::Pipeline, id: 1, project: double, needs_processing?: true) }

      before do
        relation = double('ActiveRecord::Relation')
        allow(relation).to receive(:limit).and_return([stuck_pipeline])
        allow(service).to receive(:find_stuck_pipelines).and_return(relation)
        allow(service).to receive(:pipeline_actually_stuck?).with(stuck_pipeline).and_return(true)
        allow(Gitlab::ApplicationContext).to receive(:with_context).and_yield
      end

      it 'fixes stuck pipelines' do
        expect_next_instance_of(Ci::PipelineProcessing::AtomicProcessingService) do |atomic_service|
          expect(atomic_service).to receive(:execute).and_return(true)
        end
        allow(stuck_pipeline).to receive(:reload).and_return(stuck_pipeline)
        allow(stuck_pipeline).to receive(:needs_processing?).and_return(false)
        allow(service).to receive(:log_fixing_message)
        allow(service).to receive(:log_fix_result)

        result = service.execute

        expect(result[:stuck_pipelines_fixed]).to eq(1)
      end

      it 'logs the fixing attempt' do
        allow_next_instance_of(Ci::PipelineProcessing::AtomicProcessingService) do |atomic_service|
          allow(atomic_service).to receive(:execute).and_return(true)
        end
        allow(stuck_pipeline).to receive(:reload).and_return(stuck_pipeline)
        allow(stuck_pipeline).to receive(:needs_processing?).and_return(false)
        allow(service).to receive(:log_fix_result)

        expect(service).to receive(:log_fixing_message).with(stuck_pipeline)

        service.execute
      end

      it 'logs the fix result' do
        allow_next_instance_of(Ci::PipelineProcessing::AtomicProcessingService) do |atomic_service|
          allow(atomic_service).to receive(:execute).and_return(true)
        end
        allow(stuck_pipeline).to receive(:reload).and_return(stuck_pipeline)
        allow(stuck_pipeline).to receive(:needs_processing?).and_return(false)
        allow(service).to receive(:log_fixing_message)

        expect(service).to receive(:log_fix_result).with(stuck_pipeline, success: true)

        service.execute
      end

      context 'when pipeline still needs processing after fix' do
        before do
          allow_next_instance_of(Ci::PipelineProcessing::AtomicProcessingService) do |atomic_service|
            allow(atomic_service).to receive(:execute).and_return(true)
          end
          allow(stuck_pipeline).to receive(:reload).and_return(stuck_pipeline)
          allow(stuck_pipeline).to receive(:needs_processing?).and_return(true)
          allow(service).to receive(:log_fixing_message)
          allow(service).to receive(:log_fix_result)
        end

        it 'enqueues PipelineProcessWorker with delay' do
          expect(PipelineProcessWorker).to receive(:perform_in).with(30.seconds, stuck_pipeline.id)

          service.execute
        end
      end

      context 'when atomic processing service fails' do
        before do
          allow_next_instance_of(Ci::PipelineProcessing::AtomicProcessingService) do |atomic_service|
            allow(atomic_service).to receive(:execute).and_return(false)
          end
          allow(service).to receive(:log_fixing_message)
        end

        it 'logs failure and does not count as fixed' do
          expect(service).to receive(:log_fix_result).with(stuck_pipeline, success: false)

          result = service.execute

          expect(result[:stuck_pipelines_fixed]).to eq(0)
        end
      end

      context 'when an exception occurs' do
        before do
          allow_next_instance_of(Ci::PipelineProcessing::AtomicProcessingService) do |atomic_service|
            allow(atomic_service).to receive(:execute).and_raise(StandardError, "Test error")
          end
          allow(service).to receive(:log_fixing_message)
        end

        it 'tracks the exception and does not count as fixed' do
          expect(service).to receive(:track_exception_for_pipeline).with(
            instance_of(StandardError),
            stuck_pipeline
          )

          result = service.execute

          expect(result[:stuck_pipelines_fixed]).to eq(0)
        end
      end
    end

    context 'when pipeline is not actually stuck' do
      let(:pipeline) { instance_double(Ci::Pipeline, id: 1, project: double) }

      before do
        relation = double('ActiveRecord::Relation')
        allow(relation).to receive(:limit).and_return([pipeline])
        allow(service).to receive(:find_stuck_pipelines).and_return(relation)
        allow(service).to receive(:pipeline_actually_stuck?).with(pipeline).and_return(false)
        allow(Gitlab::ApplicationContext).to receive(:with_context).and_yield
      end

      it 'does not attempt to fix non-stuck pipelines' do
        expect(Ci::PipelineProcessing::AtomicProcessingService).not_to receive(:new)

        result = service.execute

        expect(result[:stuck_pipelines_fixed]).to eq(0)
      end
    end
  end

  describe '#pipeline_actually_stuck?' do
    let(:pipeline) { instance_double(Ci::Pipeline) }

    context 'when pipeline needs processing and all jobs are stopped' do
      before do
        allow(pipeline).to receive(:needs_processing?).and_return(true)
        statuses = double
        allow(pipeline).to receive(:statuses).and_return(statuses)
        allow(statuses).to receive(:latest).and_return(statuses)
        allow(statuses).to receive(:pluck).with(:status).and_return(['success', 'failed'])
      end

      it 'returns true' do
        expect(service.send(:pipeline_actually_stuck?, pipeline)).to be_truthy
      end
    end

    context 'when pipeline does not need processing' do
      before do
        allow(pipeline).to receive(:needs_processing?).and_return(false)
      end

      it 'returns false' do
        expect(service.send(:pipeline_actually_stuck?, pipeline)).to be_falsey
      end
    end

    context 'when pipeline has running jobs' do
      before do
        allow(pipeline).to receive(:needs_processing?).and_return(true)
        statuses = double
        allow(pipeline).to receive(:statuses).and_return(statuses)
        allow(statuses).to receive(:latest).and_return(statuses)
        allow(statuses).to receive(:pluck).with(:status).and_return(['success', 'running'])
      end

      it 'returns false' do
        expect(service.send(:pipeline_actually_stuck?, pipeline)).to be_falsey
      end
    end
  end
end
