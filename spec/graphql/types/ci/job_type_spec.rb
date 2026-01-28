# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Ci::JobType, feature_category: :continuous_integration do
  include GraphqlHelpers

  specify { expect(described_class.graphql_name).to eq('CiJob') }
  specify { expect(described_class).to expose_permissions_using(Types::PermissionTypes::Ci::Job) }

  it 'exposes the expected fields' do
    expected_fields = %i[
      active
      allow_failure
      artifacts
      browse_artifacts_path
      cancelable
      commitPath
      coverage
      created_at
      created_by_tag
      detailedStatus
      duration
      downstreamPipeline
      erasedAt
      finished_at
      id
      jobCreationInputs
      jobInputValues
      kind
      manual_job
      manual_variables
      name
      needs
      pipeline
      playable
      previousStageJobs
      previousStageJobsOrNeeds
      project
      queued_at
      queued_duration
      refName
      refPath
      retryable
      retryPath
      retried
      runner
      runnerManager
      scheduledAt
      schedulingType
      shortSha
      source
      stage
      started_at
      status
      stuck
      tags
      triggered
      userPermissions
      webPath
      playPath
      canPlayJob
      scheduled
      trace
      failure_message
      exit_code
    ]

    expect(described_class).to have_graphql_fields(*expected_fields)
  end

  describe '#web_path' do
    subject { resolve_field(:web_path, job, current_user: user, object_type: described_class) }

    let_it_be(:user) { create(:user) }
    let_it_be(:project) { create(:project, :repository) }

    context 'when the job is a regular build' do
      let(:job) { create(:ci_build, project: project, user: user) }

      it 'returns the project job path' do
        expected_path = "/#{project.full_path}/-/jobs/#{job.id}"
        is_expected.to eq(expected_path)
      end
    end

    context 'when the job is a bridge' do
      let(:job) { create(:ci_bridge, project: project, user: user) }

      it 'returns nil' do
        is_expected.to be_nil
      end
    end
  end

  describe '#retry_path' do
    subject { resolve_field(:retry_path, job, current_user: user, object_type: described_class) }

    let_it_be(:project) { create(:project, :repository) }
    let_it_be(:user) { create(:user) }

    context 'when the build is retryable' do
      let_it_be(:job) { create(:ci_build, :retryable, project: project) }

      it 'returns the retry path for the job' do
        is_expected.to eq("/#{project.full_path}/-/jobs/#{job.id}/retry")
      end
    end

    context 'when the build is not retryable' do
      let_it_be(:job) { create(:ci_build, project: project) }

      it 'returns nil' do
        is_expected.to be_nil
      end
    end
  end

  describe '#browse_artifacts_path' do
    subject { resolve_field(:browse_artifacts_path, build, current_user: user, object_type: described_class) }

    let_it_be(:project) { create(:project) }
    let(:user) { create(:user) }
    let(:build) { create(:ci_build, :artifacts, project: project, user: user) }

    it 'returns the path to browse the artifacts of the job' do
      is_expected.to eq("/#{project.full_path}/-/jobs/#{build.id}/artifacts/browse")
    end
  end

  describe '#triggered' do
    subject { resolve_field(:triggered, build, current_user: user, object_type: described_class) }

    let_it_be(:project) { create(:project) }
    let_it_be(:user) { create(:user) }

    context 'when not triggered' do
      let_it_be(:pipeline) { create(:ci_empty_pipeline, project: project) }
      let_it_be(:build) { create(:ci_build, pipeline: pipeline, project: project, user: user) }

      it 'returns false' do
        expect(build.pipeline).to receive(:trigger_id).and_call_original
        is_expected.to be(false)
      end
    end

    context 'when triggered' do
      let_it_be(:trigger) { create(:ci_trigger, project: project) }
      let_it_be(:pipeline) { create(:ci_empty_pipeline, trigger: trigger, project: project) }
      let_it_be(:build) { create(:ci_build, pipeline: pipeline, project: project, user: user) }

      it 'returns true' do
        expect(build.pipeline).to receive(:trigger_id).and_call_original
        is_expected.to be(true)
      end
    end
  end

  describe '#job_creation_inputs' do
    let(:job_creation_inputs) do
      resolve_field(:job_creation_inputs, job, current_user: user, object_type: described_class)
    end

    let_it_be(:project) { create(:project) }
    let_it_be(:user) { create(:user) }

    context 'when job is not a Build' do
      let(:job) { create(:ci_bridge, project: project) }

      it 'returns nil' do
        expect(job_creation_inputs).to be_nil
      end
    end

    context 'when job has no inputs' do
      let(:job) { create(:ci_build, project: project) }

      it 'returns an empty array' do
        expect(job_creation_inputs).to eq([])
      end
    end

    context 'when job has inputs configuration' do
      let(:inputs_spec) do
        {
          environment: { type: 'string', default: 'staging' },
          version: { type: 'string' }
        }
      end

      let(:job) { create(:ci_build, project: project, options: { inputs: inputs_spec }) }

      it 'returns input specifications as hashes' do
        expect(job_creation_inputs).to be_an(Array)
        expect(job_creation_inputs.size).to eq(2)
        expect(job_creation_inputs).to all(be_a(Hash))
        expect(job_creation_inputs.pluck(:name)).to contain_exactly(:environment, :version)
      end
    end
  end

  describe '#job_input_values' do
    let(:job_input_values) { resolve_field(:job_input_values, job, current_user: user, object_type: described_class) }

    let_it_be(:project) { create(:project) }
    let_it_be(:user) { create(:user) }

    context 'when job is not a Build' do
      let(:job) { create(:ci_bridge, project: project) }

      it 'returns nil' do
        expect(job_input_values).to be_nil
      end
    end

    context 'when job has no persisted input values' do
      let(:job) { create(:ci_build, project: project) }

      it 'returns an empty array' do
        expect(job_input_values).to be_empty
      end
    end

    context 'when job has persisted input values' do
      let(:job) { create(:ci_build, project: project) }

      before do
        create(:ci_job_input, job: job, project: project, name: 'environment', value: 'production')
        create(:ci_job_input, job: job, project: project, name: 'debug', value: true)
      end

      it 'returns the persisted input values' do
        expect(job_input_values).to be_an(Array)
        expect(job_input_values.size).to eq(2)
        expect(job_input_values.pluck(:name)).to contain_exactly('environment', 'debug')
        expect(job_input_values.pluck(:value)).to contain_exactly('production', true)
      end
    end
  end
end
