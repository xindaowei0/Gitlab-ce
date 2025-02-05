# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::CreateWorkloadService, feature_category: :continuous_integration do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:image) { 'test_docker_image' }
  let_it_be(:source) { :duo_workflow }
  let_it_be(:commands) { ['echo hello world'] }
  let_it_be(:variables) { [{ key: 'MY_ENV_VAR', value: 'my env var value' }] }

  let_it_be(:workload_params) do
    {
      image: image,
      source: source,
      commands: commands,
      variables: variables
    }
  end

  describe '#execute' do
    subject(:execute) do
      described_class.new(project, user, workload_params).execute
    end

    context 'when pipeline creation is success' do
      before_all do
        project.add_maintainer(user)
      end

      it 'starts a pipeline to execute workload' do
        expect_next_instance_of(Ci::CreatePipelineService, project, user,
          hash_including(ref: project.default_branch_or_main)) do |pipeline_service|
          expect(pipeline_service).to receive(:execute)
                                        .and_call_original
        end
        expect(execute).to be_success
        expect(execute.payload).to be_a(Ci::Pipeline)

        pipeline = execute.payload
        expect(pipeline.full_error_messages).to eq('')
      end
    end

    context 'when ci pipeline could not be created' do
      let(:pipeline) do
        instance_double(Ci::Pipeline, created_successfully?: false, full_error_messages: 'I am an error')
      end

      let(:service_response) { ServiceResponse.error(message: 'Error in creating pipeline', payload: pipeline) }

      before do
        allow_next_instance_of(::Ci::CreatePipelineService) do |instance|
          allow(instance).to receive(:execute).and_return(service_response)
        end
      end

      it 'does not start a pipeline to execute workflow' do
        expect(execute).to be_error
        expect(execute.message).to eq('Error in creating pipeline')

        pipeline = execute.payload
        expect(pipeline.full_error_messages).to eq('I am an error')
      end
    end
  end
end
