# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::Gitlab::Ci::Pipeline::Chain::Limit::Deployments, feature_category: :pipeline_composition do
  let_it_be(:namespace) { create(:namespace) }
  let_it_be(:project, reload: true) { create(:project, namespace: namespace) }
  let_it_be(:plan_limits, reload: true) { create(:plan_limits, :default_plan) }

  let(:pipeline_seed) { instance_double(::Gitlab::Ci::Pipeline::Seed::Pipeline, deployments_count: 2) }

  let(:command) do
    Gitlab::Ci::Pipeline::Chain::Command.new(
      project: project,
      pipeline_seed: pipeline_seed)
  end

  let(:pipeline) { build(:ci_pipeline, project: project) }
  let(:step) { described_class.new(pipeline, command) }

  subject(:perform) { step.perform! }

  context 'when pipeline deployments limit is exceeded' do
    before do
      plan_limits.update!(ci_pipeline_deployments: 1)
    end

    it 'fails the creation with failure reason' do
      perform

      expect(pipeline).not_to be_persisted
      expect(command.creation_exit_status).to be_failed
      expect(pipeline.failure_reason).to eq('deployments_limit_exceeded')
    end

    it 'breaks the chain' do
      perform

      expect(step.break?).to be true
    end

    context 'when persist_pipeline_errors_outside_sequence feature flag is disabled' do
      before do
        stub_feature_flags(persist_pipeline_errors_outside_sequence: false)
      end

      context 'when saving incompleted pipelines' do
        before do
          allow(command).to receive(:save_incompleted).and_return(true)
        end

        it 'drops the pipeline' do
          perform

          expect(pipeline).to be_persisted
          expect(pipeline.reload).to be_failed
          expect(pipeline).to be_deployments_limit_exceeded
        end

        it 'breaks the chain' do
          perform

          expect(step.break?).to be true
        end

        it 'calls increment_pipeline_failure_reason_counter' do
          counter = Gitlab::Metrics.counter(:gitlab_ci_pipeline_failure_reasons, 'desc')
          expect { perform }.to change { counter.get(reason: 'deployments_limit_exceeded') }.by(1)
        end
      end

      context 'when not saving incomplete pipelines' do
        before do
          allow(command).to receive(:save_incompleted).and_return(false)
        end

        it 'does not persist the pipeline' do
          perform

          expect(pipeline).not_to be_persisted
        end

        it 'breaks the chain' do
          perform

          expect(step.break?).to be true
        end

        it 'adds an informative error to the pipeline' do
          perform

          expect(pipeline.errors.added?(
            :base, 'Pipeline has too many deployments! Requested 2, but the limit is 1.'))
            .to be true
        end

        it 'increments the error metric' do
          expect(command)
            .to receive(:increment_pipeline_failure_reason_counter)
            .with(:deployments_limit_exceeded)

          perform
        end
      end
    end

    it 'logs the error' do
      expect(Gitlab::ErrorTracking).to receive(:log_exception).with(
        instance_of(Gitlab::Ci::Limit::LimitExceededError),
        { project_id: project.id, plan: namespace.actual_plan_name }
      )

      perform
    end
  end

  context 'when pipeline deployments limit is not exceeded' do
    before do
      plan_limits.update!(ci_pipeline_deployments: 100)
    end

    it 'does not break the chain' do
      perform

      expect(step.break?).to be false
    end

    it 'does not invalidate the pipeline' do
      perform

      expect(pipeline.errors).to be_empty
    end

    it 'does not log any error' do
      expect(Gitlab::ErrorTracking).not_to receive(:track_exception)

      perform
    end
  end
end
