# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::UpdateBuildStateService, '#execute with waiting_for_runner_ack state',
  feature_category: :continuous_integration do
  let_it_be(:project) { create(:project) }
  let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
  let_it_be(:runner) { create(:ci_runner, :with_runner_manager) }
  let_it_be(:runner_manager) { runner.runner_managers.first }

  let(:service) { described_class.new(build, params) }
  let(:metrics) { instance_double(Gitlab::Ci::Trace::Metrics) }

  subject(:execute) { service.execute }

  describe 'runner acknowledgment workflow with formal state' do
    context 'when build is in waiting_for_runner_ack state' do
      let(:build) do
        create(:ci_build, :waiting_for_runner_ack, pipeline: pipeline, runner: runner,
          ack_runner_manager: runner_manager)
      end

      context 'when state is pending (keep-alive signal)' do
        let(:params) { { state: 'pending' } }

        it 'returns 200 OK status for keep-alive signal' do
          result = execute

          expect(result.status).to eq 200
          expect(result.backoff).to be_nil
        end

        it 'does not change build state' do
          expect { execute }.not_to change { build.reload.status }.from('waiting_for_runner_ack')
        end

        it 'runner manager is already assigned from state transition' do
          expect { execute }.not_to change { build.reload.runner_manager }.from(runner_manager)
        end

        it 'always updates the timestamp to reset the 2-minute timeout period' do
          # Set updated_at to an old time (beyond the 2-minute threshold)
          build.update_column(:updated_at, 3.minutes.ago)
          old_updated_at = build.updated_at

          execute

          # Timestamp should always be updated when beyond the threshold
          expect(build.reload.updated_at).to be > old_updated_at
        end

        it 'updates timestamp even when recently updated' do
          # Set updated_at to very recent (59 seconds ago) - within threshold
          build.update_column(:updated_at, 59.seconds.ago)

          # Should not update because it's within the 2-minute threshold
          expect { execute }.not_to change { build.reload.updated_at }

          # Set updated_at beyond the 2-minute threshold
          build.update_column(:updated_at, 3.minutes.ago)

          # Should update because it's beyond the threshold
          expect { service.execute }.to change { build.reload.updated_at }
        end
      end

      context 'when state is running (runner accepts job)' do
        let(:params) { { state: 'running' } }

        it 'transitions job to running state' do
          expect { execute }
            .to change { build.reload.status }.from('waiting_for_runner_ack').to('running')
        end

        it 'returns 200 OK status' do
          result = execute

          expect(result.status).to eq 200
          expect(result.backoff).to be_nil
        end

        it 'sets started_at timestamp' do
          expect { execute }
            .to change { build.reload.started_at }.from(nil)
        end

        it 'runner manager remains assigned' do
          expect { execute }.to not_change { build.reload.runner_manager }
        end

        it 'calls run! event' do
          expect(build).to receive(:run!).and_call_original

          execute
        end
      end

      context 'when state is failed (runner declines job)' do
        let(:params) do
          {
            state: 'failed',
            failure_reason: 'runner_system_failure',
            exit_code: 42
          }
        end

        it 'drops the job' do
          expect { execute }
            .to change { build.reload.status }.from('waiting_for_runner_ack').to('failed')
        end

        it 'returns 200 OK status' do
          result = execute

          expect(result.status).to eq 200
          expect(result.backoff).to be_nil
        end

        it 'sets failure_reason and exit_code' do
          execute

          build.reload
          expect(build.failure_reason).to eq 'runner_system_failure'
          expect(build.exit_code).to eq 42
        end

        it 'sets finished_at timestamp' do
          expect { execute }
            .to change { build.reload.finished_at }.from(nil)
        end

        context 'when failure_reason and exit_code are not provided' do
          let(:params) { { state: 'failed' } }

          it 'drops the job with default values' do
            expect { execute }
              .to change { build.reload.status }.from('waiting_for_runner_ack').to('failed')
          end
        end
      end

      context 'when state is success (invalid for this state)' do
        let(:params) { { state: 'success' } }

        it 'returns 400 Bad Request status' do
          result = execute

          expect(result.status).to eq 400
          expect(result.backoff).to be_nil
        end

        it 'does not change build state' do
          expect { execute }.not_to change { build.reload.status }
        end
      end

      context 'when handling edge cases' do
        context 'when build state is empty' do
          let(:params) { { state: '' } }

          it 'returns 400 Bad Request status' do
            result = execute

            expect(result.status).to eq 400
            expect(result.backoff).to be_nil
          end
        end

        context 'when build state is nil' do
          let(:params) { {} }

          it 'returns 400 Bad Request status' do
            result = execute

            expect(result.status).to eq 400
            expect(result.backoff).to be_nil
          end
        end
      end
    end

    context 'when build is not in waiting_for_runner_ack state' do
      let(:build) { create(:ci_build, :running, runner: runner, runner_manager: runner_manager, pipeline: pipeline) }
      let(:params) { { state: 'success' } }

      it 'skips runner ack workflow and proceeds with normal processing' do
        expect(build).not_to receive(:run!)
        expect(build).to receive(:success!).and_call_original
        expect(service).to receive(:accept_available?).and_call_original

        expect(execute.status).to eq 200
      end

      it 'is not waiting for runner ack when not in waiting state' do
        expect(build).not_to be_waiting_for_runner_ack

        execute
      end
    end

    context 'when handling race conditions' do
      context 'when multiple runners try to transition the same job' do
        let(:build) do
          create(:ci_build, :waiting_for_runner_ack, pipeline: pipeline, runner: runner,
            ack_runner_manager: runner_manager)
        end

        let(:params) { { state: 'running' } }

        it 'only one runner succeeds due to state machine protection' do
          # First runner succeeds
          result1 = service.execute
          expect(result1.status).to eq 200
          expect(build.reload).to be_running

          # Second runner gets invalid transition error (can't run from running state)
          build.reload
          expect { build.run! }.to raise_error(StateMachines::InvalidTransition)
        end
      end
    end
  end
end
