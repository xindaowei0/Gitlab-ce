# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Pipeline::Chain::Skip, feature_category: :pipeline_composition do
  let_it_be(:project, reload: true) { create(:project) }
  let_it_be(:user) { create(:user) }
  let_it_be(:pipeline, refind: true) { create(:ci_pipeline, project: project) }

  let(:command) do
    Gitlab::Ci::Pipeline::Chain::Command.new(
      project: project,
      current_user: user,
      ignore_skip_ci: false)
  end

  let(:step) { described_class.new(pipeline, command) }

  shared_examples 'detects the skip' do
    it 'breaks the chain' do
      step.perform!

      expect(step.break?).to be true
    end

    it 'sets the creation_exit_status' do
      expect { step.perform! }.not_to change { pipeline.status }

      expect(command.creation_exit_status).to be_skipped
      expect(pipeline).not_to be_skipped
    end

    context 'when feature flag persist_pipeline_errors_outside_sequence is disabled' do
      before do
        stub_feature_flags(persist_pipeline_errors_outside_sequence: false)
      end

      context 'when save_incompleted: true' do
        before do
          allow(command).to receive(:save_incompleted).and_return(true)
        end

        it 'calls ensure_project_iid! and skips the pipeline' do
          expect(pipeline).to receive(:ensure_project_iid!)

          step.perform!

          expect(pipeline.reload).to be_skipped
        end
      end

      context 'when save_incompleted: false' do
        before do
          allow(command).to receive(:save_incompleted).and_return(false)
        end

        it 'does not skip the pipeline' do
          step.perform!
          expect(pipeline).not_to be_skipped
        end
      end
    end
  end

  shared_examples 'does nothing' do
    it 'does not break the chain' do
      step.perform!
      expect(step.break?).to be false
    end

    it 'does not set the creation_exit_status' do
      step.perform!
      expect(command.creation_exit_status).to be_draft
    end

    context 'when feature flag persist_pipeline_errors_outside_sequence is disabled' do
      before do
        stub_feature_flags(persist_pipeline_errors_outside_sequence: false)
      end

      it 'does not skip a pipeline chain' do
        step.perform!
        expect(pipeline).not_to be_skipped
      end
    end
  end

  context 'when commit message does not contain skip directives' do
    it_behaves_like 'does nothing'
  end

  context 'when commit message contains skip directives' do
    before do
      allow(pipeline).to receive(:git_commit_message).and_return('commit message [ci skip]')
    end

    it_behaves_like 'detects the skip'

    context 'when ignore_skip_ci: true' do
      before do
        allow(command).to receive(:ignore_skip_ci).and_return(true)
      end

      it_behaves_like 'does nothing'
    end
  end
end
