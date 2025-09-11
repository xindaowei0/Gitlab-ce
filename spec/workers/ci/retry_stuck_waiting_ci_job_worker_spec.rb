# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::RetryStuckWaitingCiJobWorker, feature_category: :continuous_integration do
  let_it_be(:user, freeze: true) { create(:user) }
  let_it_be(:project, freeze: true) { create(:project, maintainers: [user]) }
  let_it_be(:runner, freeze: true) { create(:ci_runner, :with_runner_manager) }
  let_it_be(:pipeline, freeze: true) { create(:ci_pipeline, project: project) }
  let_it_be(:build, freeze: true) do
    create(:ci_build, :waiting_for_runner_ack, project: project, pipeline: pipeline, runner: runner,
      user: user)
  end

  let(:worker) { described_class.new }

  it_behaves_like 'an idempotent worker' do
    let(:job_args) { [build.id] }

    before do
      allow_next_instance_of(Ci::RetryWaitingJobService) do |service|
        allow(service).to receive(:execute)
      end
    end
  end

  describe '#perform' do
    subject(:perform) { worker.perform(build_id) }

    context 'when build exists' do
      let(:build_id) { build.id }
      let(:service) { instance_double(Ci::RetryWaitingJobService) }

      before do
        allow(Ci::RetryWaitingJobService).to receive(:new).with(build).and_return(service)
      end

      it 'calls RetryWaitingJobService with the build' do
        expect(Ci::RetryWaitingJobService).to receive(:new).with(build)
        expect(service).to receive(:execute)

        perform
      end

      it 'executes the service' do
        expect(service).to receive(:execute)

        perform
      end

      context 'when service execution succeeds' do
        before do
          allow(service).to receive(:execute).and_return(ServiceResponse.success)
        end

        it 'does not raise an error' do
          expect { perform }.not_to raise_error
        end
      end

      context 'when service execution fails' do
        before do
          allow(service).to receive(:execute).and_return(ServiceResponse.error(message: 'Job is not in waiting state'))
        end

        it 'does not raise an error' do
          expect { perform }.not_to raise_error
        end
      end
    end

    context 'when build does not exist' do
      let(:build_id) { non_existing_record_id }
      let(:service) { instance_double(Ci::RetryWaitingJobService) }

      before do
        allow(Ci::RetryWaitingJobService).to receive(:new).with(nil).and_return(service)
        allow(service).to receive(:execute).and_return(ServiceResponse.error(message: 'Job is not in waiting state'))
      end

      it 'calls RetryWaitingJobService with nil build' do
        expect(Ci::RetryWaitingJobService).to receive(:new).with(nil)
        expect(service).to receive(:execute)

        perform
      end

      it 'does not raise an error' do
        expect { perform }.not_to raise_error
      end
    end

    context 'when build exists but is not waiting for runner ack' do
      let(:build) { create(:ci_build, :running) }
      let(:build_id) { build.id }
      let(:service) { instance_double(Ci::RetryWaitingJobService) }

      before do
        allow(Ci::RetryWaitingJobService).to receive(:new).with(build).and_return(service)
        allow(service).to receive(:execute).and_return(ServiceResponse.error(message: 'Job is not in waiting state'))
      end

      it 'still calls the service' do
        expect(Ci::RetryWaitingJobService).to receive(:new).with(build)
        expect(service).to receive(:execute)

        perform
      end
    end
  end

  describe 'integration with RetryWaitingJobService' do
    let(:build_id) { build.id }
    let(:build) do
      create(:ci_build, :waiting_for_runner_ack, project: project, pipeline: pipeline, runner: runner, user: user)
    end

    context 'when using real service' do
      it 'creates service with correct build parameter' do
        expect(Ci::RetryWaitingJobService).to receive(:new).with(build).and_call_original

        result = nil
        expect do
          result = worker.perform(build_id)
        end.to change { Ci::Build.all.count }.by(1)

        expect(build.reload).to be_failed
        expect(build.failure_reason).to eq('runner_provisioning_timeout')
        expect(result[:job]).to be_pending
      end
    end
  end
end
