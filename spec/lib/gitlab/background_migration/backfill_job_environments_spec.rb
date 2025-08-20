# frozen_string_literal: true

require 'spec_helper'

# rubocop:disable RSpec/MultipleMemoizedHelpers -- Cannot use factories in migration specs
RSpec.describe Gitlab::BackgroundMigration::BackfillJobEnvironments, :suppress_gitlab_schemas_validate_connection,
  feature_category: :deployment_management, migration: :gitlab_ci do
  let(:organization) { table(:organizations).create!(name: 'organization', path: 'organization') }
  let(:namespace1) do
    table(:namespaces).create!(name: "namespace1", path: "namespace1", organization_id: organization.id)
  end

  let(:namespace2) do
    table(:namespaces).create!(name: "namespace2", path: "namespace2", organization_id: organization.id)
  end

  let(:ci_builds) { table(:p_ci_builds, primary_key: :id) }
  let(:ci_builds_metadata) { table(:p_ci_builds_metadata, primary_key: :id) }
  let(:ci_pipelines) { table(:p_ci_pipelines, primary_key: :id) }

  let(:projects) { table(:projects) }
  let(:environments) { table(:environments) }
  let(:deployments) { table(:deployments) }
  let(:job_environments) { table(:job_environments) }

  let!(:project1) do
    table(:projects).create!(
      namespace_id: namespace1.id,
      project_namespace_id: namespace1.id,
      organization_id: organization.id
    )
  end

  let!(:project2) do
    table(:projects).create!(
      namespace_id: namespace2.id,
      project_namespace_id: namespace2.id,
      organization_id: organization.id
    )
  end

  let!(:staging1) { environments.create!(project_id: project1.id, name: 'staging1', slug: 'stg1') }
  let!(:staging2) { environments.create!(project_id: project2.id, name: 'staging2', slug: 'stg2') }
  let!(:production1) { environments.create!(project_id: project1.id, name: 'production1', slug: 'prod1') }
  let!(:production2) { environments.create!(project_id: project2.id, name: 'production2', slug: 'prod2') }

  let!(:pipeline1) { ci_pipelines.create!(partition_id: 100, project_id: project1.id) }
  let!(:pipeline2) { ci_pipelines.create!(partition_id: 100, project_id: project2.id) }

  let!(:build1) do
    ci_builds.create!(partition_id: pipeline1.partition_id, commit_id: pipeline1.id, project_id: project1.id)
  end

  let!(:build2) do
    ci_builds.create!(partition_id: pipeline2.partition_id, commit_id: pipeline2.id, project_id: project2.id)
  end

  let!(:build3) do
    ci_builds.create!(partition_id: pipeline1.partition_id, commit_id: pipeline1.id, project_id: project1.id)
  end

  let!(:build4) do
    ci_builds.create!(partition_id: pipeline2.partition_id, commit_id: pipeline2.id, project_id: project2.id)
  end

  let!(:build5) do
    ci_builds.create!(partition_id: pipeline1.partition_id, commit_id: pipeline1.id, project_id: project1.id)
  end

  let!(:build6) do
    ci_builds.create!(partition_id: pipeline2.partition_id, commit_id: pipeline2.id, project_id: project2.id)
  end

  let!(:build7) do
    ci_builds.create!(partition_id: pipeline1.partition_id, commit_id: pipeline1.id, project_id: project1.id)
  end

  let!(:build8) do
    ci_builds.create!(partition_id: pipeline2.partition_id, commit_id: pipeline2.id, project_id: project2.id)
  end

  let!(:deployment1) do
    deployments.create!(project_id: project1.id, environment_id: staging1.id, deployable_type: 'CommitStatus',
      deployable_id: build1.id, iid: 1, ref: 'main', sha: 'aaaaaa', tag: true, status: 0)
  end

  let!(:deployment2) do
    deployments.create!(project_id: project2.id, environment_id: staging2.id, deployable_id: build2.id, iid: 1,
      ref: 'main', sha: 'aaaaaa', tag: false, status: 0)
  end

  let!(:deployment3) do
    deployments.create!(project_id: project2.id, environment_id: production2.id, deployable_type: 'CommitStatus',
      deployable_id: build4.id, iid: 2, ref: 'main', sha: 'aaaaaa', tag: false, status: 0)
  end

  let!(:metadata1) do
    environment_name = 'staging1'
    options = { script: 'example', environment: { name: environment_name } }

    ci_builds_metadata.create!(partition_id: pipeline1.partition_id, build_id: build1.id, project_id: project1.id,
      expanded_environment_name: environment_name, config_options:  options)
  end

  let!(:metadata2) do
    environment_name = 'staging2'
    options = { environment: { name: 'staging2', action: 'stop', deployment_tier: 'staging' } }

    ci_builds_metadata.create!(partition_id: pipeline2.partition_id, build_id: build2.id, project_id: project2.id,
      expanded_environment_name: environment_name, config_options: options)
  end

  let!(:metadata3) do
    environment_name = 'production1'
    options = { script: 'example', environment: { deployment_tier: 'testing' } }

    ci_builds_metadata.create!(partition_id: pipeline1.partition_id, build_id: build3.id, project_id: project1.id,
      expanded_environment_name: environment_name, config_options: options)
  end

  let!(:metadata4) do
    environment_name = 'production2'
    options = { script: 'example',
                environment: { name: environment_name, kubernetes: { namespace: 'namespace', agent: 'agent' } } }

    ci_builds_metadata.create!(partition_id: pipeline2.partition_id, build_id: build4.id, project_id: project2.id,
      expanded_environment_name: environment_name, config_options: options)
  end

  # Skipped: environment name is blank
  let!(:metadata5) do
    environment_name = nil
    options = { script: 'example', environment: { name: 'excluded' } }

    ci_builds_metadata.create!(partition_id: pipeline1.partition_id, build_id: build5.id, project_id: project1.id,
      expanded_environment_name: environment_name, config_options: options)
  end

  # Skipped: environment name is present but environment has since been deleted
  let!(:metadata6) do
    environment_name = 'non-existing'
    options = { script: 'example', environment: { name: 'deleted' } }

    ci_builds_metadata.create!(partition_id: pipeline2.partition_id, build_id: build6.id, project_id: project2.id,
      expanded_environment_name: environment_name, config_options: options)
  end

  let!(:metadata7) do
    environment_name = 'staging1'
    options = nil

    ci_builds_metadata.create!(partition_id: pipeline1.partition_id, build_id: build7.id, project_id: project1.id,
      expanded_environment_name: environment_name, config_options: options)
  end

  # Skipped: job environment record already exists
  let!(:metadata8) do
    environment_name = 'staging2'
    options = { environment: { name: 'staging2', action: 'stop', deployment_tier: 'staging' } }

    ci_builds_metadata.create!(partition_id: pipeline2.partition_id, build_id: build8.id, project_id: project2.id,
      expanded_environment_name: environment_name, config_options: options)
  end

  let!(:existing_job_environment) do
    job_environments.create!(project_id: project2.id, environment_id: staging2.id, ci_pipeline_id: pipeline2.id,
      ci_job_id: build8.id, expanded_environment_name: staging2.name,
      options: { action: 'stop', deployment_tier: 'staging' })
  end

  let(:migration) do
    start_id, end_id = ci_builds_metadata.pick('MIN(id), MAX(id)')

    described_class.new(
      start_id: start_id,
      end_id: end_id,
      batch_table: :p_ci_builds_metadata,
      batch_column: :id,
      sub_batch_size: 2,
      pause_ms: 0,
      job_arguments: [],
      connection: Ci::ApplicationRecord.connection
    )
  end

  describe '#perform' do
    it 'constructs job_environment records from associated records', :aggregate_failures do
      expect { migration.perform }.to change { job_environments.count }.from(1).to(6)

      job_environment1 = job_environments.where(ci_job_id: build1.id).first
      expect(job_environment1).to have_attributes(
        project_id: project1.id,
        environment_id: staging1.id,
        ci_pipeline_id: pipeline1.id,
        deployment_id: deployment1.id,
        expanded_environment_name: staging1.name,
        options: {}
      )

      job_environment2 = job_environments.where(ci_job_id: build2.id).first
      expect(job_environment2).to have_attributes(
        project_id: project2.id,
        environment_id: staging2.id,
        ci_pipeline_id: pipeline2.id,
        deployment_id: nil,
        expanded_environment_name: staging2.name,
        options: { 'action' => 'stop', 'deployment_tier' => 'staging' }
      )

      job_environment3 = job_environments.where(ci_job_id: build3.id).first
      expect(job_environment3).to have_attributes(
        project_id: project1.id,
        environment_id: production1.id,
        ci_pipeline_id: pipeline1.id,
        deployment_id: nil,
        expanded_environment_name: production1.name,
        options: { 'deployment_tier' => 'testing' }
      )

      job_environment4 = job_environments.where(ci_job_id: build4.id).first
      expect(job_environment4).to have_attributes(
        project_id: project2.id,
        environment_id: production2.id,
        ci_pipeline_id: pipeline2.id,
        deployment_id: deployment3.id,
        expanded_environment_name: production2.name,
        options: { 'kubernetes' => { 'namespace' => 'namespace' } }
      )

      job_environment5 = job_environments.where(ci_job_id: build7.id).first
      expect(job_environment5).to have_attributes(
        project_id: project1.id,
        environment_id: staging1.id,
        ci_pipeline_id: pipeline1.id,
        deployment_id: nil,
        expanded_environment_name: staging1.name,
        options: {}
      )
    end
  end
end
# rubocop:enable RSpec/MultipleMemoizedHelpers
