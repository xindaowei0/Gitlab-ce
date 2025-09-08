# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::RegisterJobService, feature_category: :continuous_integration do
  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:pipeline) { create(:ci_pipeline, project: project) }

  let(:runner) { create(:ci_runner, :project, projects: [project]) }
  let(:runner_manager) { create(:ci_runner_machine, runner: runner) }
  let(:service) { described_class.new(runner, runner_manager) }

  describe 'two-phase commit feature' do
    let!(:build) { create(:ci_build, :pending, :queued, pipeline: pipeline) }

    context 'when runner supports two_phase_commit feature' do
      let(:runner_params) do
        {
          info: {
            features: {
              two_phase_commit: true
            }
          }
        }
      end

      it 'assigns runner but keeps job in pending state' do
        expect(build).to be_pending
        expect(build.runner_id).to be_nil

        result = service.execute(runner_params)

        expect(result).to be_valid
        expect(result.build).to eq(build)

        build.reload
        expect(build).to be_pending
        expect(build.runner_id).to eq(runner.id)
        expect(build.runner_manager).to be_nil
      end

      it 'removes job from pending builds queue' do
        expect { service.execute(runner_params) }
          .to change { Ci::PendingBuild.where(build: build).count }.from(1).to(0)
      end

      it 'does not create running build tracking entry' do
        expect { service.execute(runner_params) }
          .not_to change { Ci::RunningBuild.count }
      end
    end

    context 'when runner does not support two_phase_commit feature' do
      let(:runner_params) do
        {
          info: {
            features: {
              other_feature: true
            }
          }
        }
      end

      it 'transitions job directly to running state' do
        expect(build).to be_pending
        expect(build.runner_id).to be_nil

        result = service.execute(runner_params)

        expect(result).to be_valid
        expect(result.build).to eq(build)

        build.reload
        expect(build).to be_running
        expect(build.runner_id).to eq(runner.id)
        expect(build.runner_manager).to eq(runner_manager)
      end

      it 'removes job from pending builds queue' do
        expect { service.execute(runner_params) }
          .to change { Ci::PendingBuild.where(build: build).count }.from(1).to(0)
      end

      it 'creates running build tracking entry' do
        expect { service.execute(runner_params) }
          .to change { Ci::RunningBuild.count }.by(1)
      end
    end

    context 'when runner has no features specified' do
      let(:runner_params) { { info: {} } }

      it 'transitions job directly to running state (legacy behavior)' do
        expect(build).to be_pending
        expect(build.runner_id).to be_nil

        result = service.execute(runner_params)

        expect(result).to be_valid
        expect(result.build).to eq(build)

        build.reload
        expect(build).to be_running
        expect(build.runner_id).to eq(runner.id)
        expect(build.runner_manager).to eq(runner_manager)
      end
    end

    context 'when two_phase_commit feature is explicitly disabled' do
      let(:runner_params) do
        {
          info: {
            features: {
              two_phase_commit: false
            }
          }
        }
      end

      it 'transitions job directly to running state' do
        result = service.execute(runner_params)

        expect(result).to be_valid
        build.reload
        expect(build).to be_running
      end
    end

    context 'when allow_runner_job_acknowledgement feature flag is disabled' do
      before do
        stub_feature_flags(allow_runner_job_acknowledgement: false)
      end

      context 'when runner supports two_phase_commit feature' do
        let(:runner_params) do
          {
            info: {
              features: {
                two_phase_commit: true
              }
            }
          }
        end

        it 'transitions job directly to running state despite two_phase_commit support' do
          expect(build).to be_pending
          expect(build.runner_id).to be_nil

          result = service.execute(runner_params)

          expect(result).to be_valid
          expect(result.build).to eq(build)

          build.reload
          expect(build).to be_running
          expect(build.runner_id).to eq(runner.id)
          expect(build.runner_manager).to eq(runner_manager)
        end

        it 'removes job from pending builds queue' do
          expect { service.execute(runner_params) }
            .to change { Ci::PendingBuild.where(build: build).count }.from(1).to(0)
        end

        it 'creates running build tracking entry' do
          expect { service.execute(runner_params) }.to change { Ci::RunningBuild.count }.by(1)
        end

        it 'does not set waiting for runner ack' do
          result = service.execute(runner_params)

          expect(result).to be_valid
          build.reload
          expect(build.waiting_for_runner_ack?).to be_falsey
        end
      end

      context 'when runner does not support two_phase_commit feature' do
        let(:runner_params) do
          {
            info: {
              features: {
                other_feature: true
              }
            }
          }
        end

        it 'transitions job directly to running state (normal behavior)' do
          expect(build).to be_pending
          expect(build.runner_id).to be_nil

          result = service.execute(runner_params)

          expect(result).to be_valid
          expect(result.build).to eq(build)

          build.reload
          expect(build).to be_running
          expect(build.runner_id).to eq(runner.id)
          expect(build.runner_manager).to eq(runner_manager)
        end
      end
    end
  end

  describe '#supports_two_phase_commit?' do
    let(:build) { create(:ci_build, :pending, :queued, pipeline: pipeline) }

    subject { service.send(:supports_two_phase_commit?, build, params) }

    context 'when two_phase_commit feature is true' do
      let(:params) { { info: { features: { two_phase_commit: true } } } }

      it { is_expected.to be true }

      context 'when allow_runner_job_acknowledgement feature flag is disabled' do
        before do
          stub_feature_flags(allow_runner_job_acknowledgement: false)
        end

        it { is_expected.to be_falsey }
      end
    end

    context 'when two_phase_commit feature is false' do
      let(:params) { { info: { features: { two_phase_commit: false } } } }

      it { is_expected.to be false }
    end

    context 'when two_phase_commit feature is not specified' do
      let(:params) { { info: { features: {} } } }

      it { is_expected.to be false }
    end

    context 'when features are not specified' do
      let(:params) { { info: {} } }

      it { is_expected.to be false }
    end

    context 'when info is not specified' do
      let(:params) { {} }

      it { is_expected.to be false }
    end
  end
end
