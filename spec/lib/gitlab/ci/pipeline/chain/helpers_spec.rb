# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Ci::Pipeline::Chain::Helpers, feature_category: :pipeline_composition do
  let_it_be(:project) { create(:project) }
  let(:pipeline) { build(:ci_empty_pipeline, project: project) }
  let(:message) { 'message' }
  let(:helper) { helper_class.new(pipeline, command) }

  let(:command) do
    Gitlab::Ci::Pipeline::Chain::Command.new(
      project: project,
      save_incompleted: true)
  end

  let(:helper_class) do
    Class.new do
      include Gitlab::Ci::Pipeline::Chain::Helpers

      attr_accessor :pipeline, :command

      def initialize(pipeline, command)
        self.pipeline = pipeline
        self.command = command
      end
    end
  end

  describe '.warning' do
    context 'when the warning includes malicious HTML' do
      let(:message) { '<div>gimme your password</div>' }
      let(:sanitized_message) { 'gimme your password' }

      it 'sanitizes' do
        helper.warning(message)

        expect(pipeline.warning_messages[0].content).to include(sanitized_message)
      end
    end
  end

  describe '.error' do
    subject(:call_error) { helper.error(message, failure_reason: failure_reason) }

    shared_examples 'sets errors' do
      specify do
        expect(pipeline).to receive(:add_error_message).with(message).and_call_original

        call_error

        expect(command.creation_exit_status).to be_failed
        expect(pipeline.failure_reason).to eq(failure_reason&.to_s)
        expect(pipeline.errors.full_messages).to include(message)
        expect(pipeline).not_to be_persisted
      end
    end

    context 'when the error includes malicious HTML' do
      let(:message) { '<div>gimme your password</div>' }
      let(:sanitized_message) { 'gimme your password' }
      let(:failure_reason) { :config_error }

      it 'sanitizes the error and removes the HTML tags' do
        call_error

        expect(pipeline.yaml_errors).to eq(sanitized_message)
        expect(pipeline.errors[:base]).to include(sanitized_message)
      end
    end

    # TODO: remove with persist_pipeline_errors_outside_sequence feature flag
    shared_examples 'fails the pipeline without persisting it' do
      before do
        allow(command)
          .to receive(:increment_pipeline_failure_reason_counter)
          .with(failure_reason)
      end

      specify do
        call_error

        expect(pipeline).to be_failed
        expect(pipeline).not_to be_persisted
        expect(pipeline.failure_reason).to eq failure_reason&.to_s
      end
    end

    # TODO: remove with persist_pipeline_errors_outside_sequence feature flag
    shared_examples 'drops the pipeline' do
      specify do
        call_error

        expect(pipeline).to be_failed
        expect(pipeline.failure_reason).to eq(failure_reason.to_s)
        expect(pipeline).to be_persisted
      end
    end

    context 'when failure_reason is `config_error`' do
      let(:failure_reason) { :config_error }

      it_behaves_like 'sets errors'

      it 'sets the yaml_errors with the error message' do
        call_error

        expect(pipeline.yaml_errors).to eq(message)
      end

      context 'when persist_pipeline_errors_outside_sequence feature flag is disabled' do
        before do
          stub_feature_flags(persist_pipeline_errors_outside_sequence: false)
        end

        context 'if pipeline is readonly' do
          before do
            pipeline.readonly!
          end

          it_behaves_like 'fails the pipeline without persisting it'
        end

        context 'if save_incompleted: true' do
          before do
            allow(command).to receive(:save_incompleted).and_return(true)
          end

          it_behaves_like 'drops the pipeline'
        end
      end
    end

    context 'when failure_reason is nil' do
      let(:failure_reason) { nil }

      it_behaves_like 'sets errors'

      context 'when persist_pipeline_errors_outside_sequence feature flag is disabled' do
        before do
          stub_feature_flags(persist_pipeline_errors_outside_sequence: false)
        end

        context 'if pipeline is readonly' do
          before do
            pipeline.readonly!
          end

          it_behaves_like 'fails the pipeline without persisting it'
        end

        context 'if save_incompleted: true' do
          before do
            allow(command).to receive(:save_incompleted).and_return(true)
          end

          it_behaves_like 'fails the pipeline without persisting it'
        end
      end
    end

    context 'when failure_reason is present but is not `config_error`' do
      let(:failure_reason) { :size_limit_exceeded }

      it_behaves_like 'sets errors'

      context 'when persist_pipeline_errors_outside_sequence feature flag is disabled' do
        before do
          stub_feature_flags(persist_pipeline_errors_outside_sequence: false)
        end

        context 'if pipeline is readonly' do
          before do
            pipeline.readonly!
          end

          it_behaves_like 'fails the pipeline without persisting it'
        end

        context 'if save_incompleted: true' do
          before do
            allow(command).to receive(:save_incompleted).and_return(true)
          end

          it_behaves_like 'drops the pipeline'

          context 'if failure_reason is non persistable' do
            let(:failure_reason) { :filtered_by_rules }

            it_behaves_like 'fails the pipeline without persisting it'

            it 'tracks failure event' do
              expect(command)
                .to receive(:increment_pipeline_failure_reason_counter)
                .with(failure_reason)

              call_error
            end
          end
        end
      end
    end
  end
end
