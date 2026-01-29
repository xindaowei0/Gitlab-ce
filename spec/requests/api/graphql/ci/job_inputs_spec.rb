# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Query.project.job.inputs', feature_category: :continuous_integration do
  include GraphqlHelpers

  let_it_be(:project) { create(:project, :repository) }
  let(:query) do
    %(
      query {
        project(fullPath: "#{project.full_path}") {
          job(id: "#{job.to_global_id}") {
            inputsSpec {
              name
              type
              default
              required
            }
            inputValues {
              name
              value
            }
          }
        }
      }
    )
  end

  let_it_be(:user) { create(:user) }

  before_all do
    project.add_developer(user)
  end

  describe 'inputsSpec' do
    context 'when job is not a Build' do
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
      let(:job) { create(:ci_bridge, project: project, pipeline: pipeline) }

      it 'returns nil' do
        post_graphql(query, current_user: user)

        expect(graphql_data_at(:project, :job, :inputsSpec)).to be_nil
      end
    end

    context 'when job has no inputs' do
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
      let(:job) { create(:ci_build, project: project, pipeline: pipeline) }

      it 'returns an empty array' do
        post_graphql(query, current_user: user)

        expect(graphql_data_at(:project, :job, :inputsSpec)).to eq([])
      end
    end

    context 'when job has inputs configuration' do
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }

      let(:inputs_spec) do
        {
          environment: { type: 'string', default: 'staging' },
          version: { type: 'string' }
        }
      end

      let(:job) { create(:ci_build, project: project, pipeline: pipeline, options: { inputs: inputs_spec }) }

      it 'returns input specifications' do
        post_graphql(query, current_user: user)

        inputs = graphql_data_at(:project, :job, :inputsSpec)
        expect(inputs).to be_an(Array)
        expect(inputs.size).to eq(2)
        expect(inputs.pluck('name')).to contain_exactly('environment', 'version')
      end
    end
  end

  describe 'inputValues' do
    context 'when job is not a Build' do
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
      let(:job) { create(:ci_bridge, project: project, pipeline: pipeline) }

      it 'returns nil' do
        post_graphql(query, current_user: user)

        expect(graphql_data_at(:project, :job, :inputValues)).to be_nil
      end
    end

    context 'when job has no persisted input values' do
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
      let(:job) { create(:ci_build, project: project, pipeline: pipeline) }

      it 'returns an empty array' do
        post_graphql(query, current_user: user)

        expect(graphql_data_at(:project, :job, :inputValues)).to be_empty
      end
    end

    context 'when job has persisted input values' do
      let_it_be(:pipeline) { create(:ci_pipeline, project: project) }
      let(:job) { create(:ci_build, project: project, pipeline: pipeline) }

      before do
        create(:ci_job_input, job: job, project: project, name: 'environment', value: 'production')
        create(:ci_job_input, job: job, project: project, name: 'debug', value: true)
      end

      it 'returns the persisted input values' do
        post_graphql(query, current_user: user)

        input_values = graphql_data_at(:project, :job, :inputValues)
        expect(input_values).to be_an(Array)
        expect(input_values.size).to eq(2)
        expect(input_values.pluck('name')).to contain_exactly('environment', 'debug')
        expect(input_values.pluck('value')).to contain_exactly('production', true)
      end
    end
  end
end
