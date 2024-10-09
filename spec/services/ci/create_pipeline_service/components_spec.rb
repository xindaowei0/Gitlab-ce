# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::CreatePipelineService, :yaml_processor_feature_flag_corectness,
  feature_category: :pipeline_composition do
  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:user)    { project.first_owner }

  let(:ref)      { 'refs/heads/master' }
  let(:source)   { :push }
  let(:service)  { described_class.new(project, user, { ref: ref }) }
  let(:pipeline) { service.execute(source).payload }

  context 'when the component is in the same server' do
    let(:components_project) do
      create(:project, :repository, creator: user, namespace: user.namespace)
    end

    let(:component_path) do
      "#{Gitlab.config.gitlab.host}/#{components_project.full_path}/my-component@v0.1"
    end

    let(:template) do
      <<~YAML
        spec:
          inputs:
            stage:
            suffix:
              default: my-job
        ---
        test-$[[ inputs.suffix ]]:
          stage: $[[ inputs.stage ]]
          script: run tests
      YAML
    end

    let(:sha) do
      components_project.repository.create_file(
        user,
        'templates/my-component/template.yml',
        template,
        message: 'Add my first CI component',
        branch_name: 'master'
      )
    end

    let(:config) do
      <<~YAML
        include:
          - component: #{component_path}
            inputs:
              stage: my-stage

        stages:
          - my-stage

        test-1:
          stage: my-stage
          script: run test-1
      YAML
    end

    before do
      stub_ci_pipeline_yaml_file(config)
    end

    context 'when there is no version with specified tag' do
      before do
        components_project.repository.add_tag(user, 'v0.01', sha)
      end

      it 'does not create a pipeline' do
        expect(pipeline).to be_persisted
        expect(pipeline.yaml_errors)
          .to include "my-component@v0.1' - content not found"
      end
    end

    context 'when there is a proper revision available' do
      before do
        components_project.repository.add_tag(user, 'v0.1', sha)
      end

      context 'when component is valid' do
        it 'creates a pipeline using a pipeline component' do
          expect(pipeline).to be_persisted
          expect(pipeline.yaml_errors).to be_blank
          expect(pipeline.statuses.count).to eq 2
          expect(pipeline.statuses.map(&:name)).to match_array %w[test-1 test-my-job]
        end
      end

      context 'when interpolation is invalid' do
        let(:template) do
          <<~YAML
            spec:
              inputs:
                stage:
            ---
            test:
              stage: $[[ inputs.stage ]]
              script: rspec --suite $[[ inputs.suite ]]
          YAML
        end

        it 'does not create a pipeline' do
          expect(pipeline).to be_persisted
          expect(pipeline.yaml_errors)
            .to include 'unknown interpolation key: `suite`'
        end
      end

      context 'when there is a syntax error in the template' do
        let(:template) do
          <<~YAML
            spec:
              inputs:
                stage:
            ---
            :test
              stage: $[[ inputs.stage ]]
          YAML
        end

        it 'does not create a pipeline' do
          expect(pipeline).to be_persisted
          expect(pipeline.yaml_errors)
            .to include 'mapping values are not allowed'
        end
      end
    end
  end

  context 'when the component is in another server' do
    let(:server) { 'http://gdk.test:3000' }
    let(:component_path) { 'my-namespace/my-project/my-component' }
    let(:version) { '1.0.0' }
    let(:full_path) { "#{server}/#{component_path}@#{version}" }

    let(:content) do
      <<~YAML
        spec:
          inputs:
            stage:
            suffix:
              default: my-job
        ---
        test-$[[ inputs.suffix ]]:
          stage: $[[ inputs.stage ]]
          script: run tests
      YAML
    end

    let(:config) do
      <<~YAML
        include:
          - component: #{full_path}
            inputs:
              stage: my-stage

        stages:
          - my-stage

        test-1:
          stage: my-stage
          script: run test-1
      YAML
    end

    before do
      stub_ci_pipeline_yaml_file(config)

      stub_request(
        :get,
        "#{server}/api/v4/projects/my-namespace%2Fmy-project/components/my-component?version=#{version}"
      ).to_return(status: 200, body: { content: content }.to_json)
    end

    it 'creates a pipeline using a pipeline component' do
      expect(pipeline).to be_persisted
      expect(pipeline.yaml_errors).to be_blank
      expect(pipeline.statuses.count).to eq 2
      expect(pipeline.statuses.map(&:name)).to match_array %w[test-1 test-my-job]
    end
  end
end
