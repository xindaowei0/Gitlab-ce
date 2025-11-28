# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Ci::Build queue management with waiting_for_runner_ack state',
  feature_category: :continuous_integration do
  let_it_be(:project) { create(:project) }
  let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
  let_it_be(:runner) { create(:ci_runner, :with_runner_manager) }
  let_it_be(:runner_manager) { runner.runner_managers.first }

  describe 'queue management during state transitions' do
    context 'when transitioning pending -> waiting_for_runner_ack' do
      let(:build) { create(:ci_build, :pending, :queued, pipeline: pipeline) }

      it 'removes build from pending queue' do
        # Build should be in pending queue initially
        expect(Ci::PendingBuild.where(build_id: build.id)).to exist

        # Transition to waiting_for_runner_ack
        build.runner = runner
        build.runner_manager = runner_manager
        build.acknowledge_runner!

        # Build should be removed from pending queue
        expect(Ci::PendingBuild.where(build_id: build.id)).not_to exist
      end

      it 'does not add build to running builds table' do
        build.runner = runner
        build.runner_manager = runner_manager
        build.acknowledge_runner!

        expect(Ci::RunningBuild.where(build_id: build.id)).not_to exist
      end
    end

    context 'when transitioning waiting_for_runner_ack -> running' do
      let(:build) do
        create(:ci_build, :waiting_for_runner_ack, pipeline: pipeline, runner: runner,
          ack_runner_manager: runner_manager)
      end

      it 'build is not in pending queue' do
        expect(Ci::PendingBuild.where(build_id: build.id)).not_to exist
      end

      it 'adds build to running builds table' do
        build.run!

        expect(Ci::RunningBuild.where(build_id: build.id)).to exist
      end

      it 'build remains not in pending queue after transition' do
        build.run!

        expect(Ci::PendingBuild.where(build_id: build.id)).not_to exist
      end
    end

    context 'when transitioning waiting_for_runner_ack -> failed' do
      let(:build) do
        create(:ci_build, :waiting_for_runner_ack, pipeline: pipeline, runner: runner,
          ack_runner_manager: runner_manager)
      end

      it 'build is not in pending queue before transition' do
        expect(Ci::PendingBuild.where(build_id: build.id)).not_to exist
      end

      it 'build remains not in pending queue after transition' do
        build.drop!(:runner_provisioning_timeout)

        expect(Ci::PendingBuild.where(build_id: build.id)).not_to exist
      end

      it 'does not add build to running builds table' do
        build.drop!(:runner_provisioning_timeout)

        expect(Ci::RunningBuild.where(build_id: build.id)).not_to exist
      end
    end

    context 'when transitioning waiting_for_runner_ack -> canceled' do
      let(:build) do
        create(:ci_build, :waiting_for_runner_ack, pipeline: pipeline, runner: runner,
          ack_runner_manager: runner_manager)
      end

      it 'build is not in pending queue after cancellation' do
        build.cancel!

        expect(Ci::PendingBuild.where(build_id: build.id)).not_to exist
      end

      it 'does not add build to running builds table' do
        build.cancel!

        expect(Ci::RunningBuild.where(build_id: build.id)).not_to exist
      end
    end
  end

  describe 'queue state verification' do
    context 'for build in waiting_for_runner_ack state' do
      let(:build) do
        create(:ci_build, :waiting_for_runner_ack, pipeline: pipeline, runner: runner,
          ack_runner_manager: runner_manager)
      end

      it 'is not in pending builds queue' do
        expect(Ci::PendingBuild.where(build_id: build.id)).not_to exist
      end

      it 'is not in running builds table' do
        expect(Ci::RunningBuild.where(build_id: build.id)).not_to exist
      end

      it 'has runner assigned' do
        expect(build.runner).to eq(runner)
      end

      it 'has runner_manager assigned' do
        expect(build.runner_manager).to eq(runner_manager)
      end
    end
  end

  describe 'UpdateBuildQueueService#pop validation' do
    let(:service) { Ci::UpdateBuildQueueService.new }
    let(:build) { create(:ci_build, :pending, pipeline: pipeline) }

    it 'allows popping from pending state' do
      # Create a mock transition
      transition = instance_double(StateMachines::Transition, from: 'pending', to: 'waiting_for_runner_ack')
      allow(transition).to receive(:within_transaction).and_yield

      expect { service.pop(build, transition) }.not_to raise_error
    end

    it 'raises error when popping from non-pending state' do
      build.update_column(:status, 'waiting_for_runner_ack')

      transition = instance_double(StateMachines::Transition, from: 'waiting_for_runner_ack', to: 'running')

      expect { service.pop(build, transition) }.to raise_error(Ci::UpdateBuildQueueService::InvalidQueueTransition)
    end
  end
end
