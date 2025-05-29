# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::CreatePipelineService, '#log_pipeline_creation', feature_category: :pipeline_composition do # rubocop:disable RSpec/SpecFilePathFormat -- we breakdown Ci::CreatePipelineService E2E tests this way
  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:user) { project.first_owner }

  let(:service) { described_class.new(project, user, ref: 'master') }

  subject(:create_pipeline) { service.execute(:push) }

  before do
    stub_ci_pipeline_yaml_file(config)
  end

  context 'when pipeline created successfully' do
    let(:config) do
      <<~YAML
      test:
        script: echo hello
      YAML
    end

    it 'logs pipeline creation with context information' do
      allow(Gitlab::AppLogger).to receive(:info)
      expect(Gitlab::AppLogger).to receive(:info).with(
        hash_including(
          'class' => described_class.name,
          'pipeline_status' => 'created',
          'source' => 'push',
          'meta.user_id' => user.id,
          'meta.project' => project.full_path)
      )

      create_pipeline
    end

    context 'when feature flag log_pipeline_creation_result is disabled' do
      before do
        stub_feature_flags(log_pipeline_creation_result: false)
      end

      it 'does not log anything' do
        allow(Gitlab::AppLogger).to receive(:info)
        expect(Gitlab::AppLogger).not_to receive(:info).with(
          hash_including(
            'class' => described_class.name,
            'pipeline_status' => 'created',
            'source' => 'push',
            'meta.user_id' => user.id,
            'meta.project' => project.full_path)
        )

        create_pipeline
      end
    end
  end

  context 'when pipeline creation fails' do
    let(:config) do
      <<~YAML
      test:
        invalid: keyword
      YAML
    end

    it 'includes error message when provided' do
      allow(Gitlab::AppLogger).to receive(:info)
      expect(Gitlab::AppLogger).to receive(:info).with(
        hash_including(
          'class' => described_class.name,
          'pipeline_status' => 'failed',
          'source' => 'push',
          'meta.user_id' => user.id,
          'meta.project' => project.full_path,
          'error_message' => 'jobs test config should implement the script:, run:, or trigger: keyword')
      )

      create_pipeline
    end
  end
end
