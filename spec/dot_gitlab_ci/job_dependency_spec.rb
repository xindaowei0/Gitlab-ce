# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'ci jobs dependency', feature_category: :tooling do
  include RepoHelpers

  let_it_be(:group)   { create(:group, path: 'ci-org') }
  let_it_be(:user)    { create(:user) }
  let_it_be(:project) { create(:project, :empty_repo, group: group, path: "ci") }
  let_it_be(:ci_glob) { Dir.glob("{.gitlab-ci.yml,.gitlab/**/*.yml}").freeze }

  let(:gitlab_com_variables_attributes_base) do
    [
      { key: 'CI_SERVER_HOST', value: 'gitlab.com' },
      { key: 'CI_PROJECT_NAMESPACE', value: 'gitlab-org/gitlab' }
    ]
  end

  around(:all) do |example|
    with_net_connect_allowed { example.run } # creating pipeline requires network call because it fetches some templates
  end

  def fake_gitlab_com
    load "config/settings.rb"
    Settings['gitlab']['host'] = "gitlab.com" # Note, because of this stub, ci components won't work
    Settings['gitlab']['port'] = 80
    load "config/initializers/1_settings.rb"
    load "config/initializers/asset_proxy_settings.rb"
  end

  before_all do
    fake_gitlab_com
    project.add_developer(user)

    sync_local_files_to_project(
      project,
      user,
      project.default_branch,
      files: ci_glob
    )
  end


  context 'with gitlab.com gitlab-org/gitlab master pipeline' do
    let(:content) do
      project.repository.blob_at(project.default_branch, '.gitlab-ci.yml').data
    end

    shared_examples 'master pipeline' do |trigger_source|
      subject(:pipeline) do
        Ci::CreatePipelineService.new(project, user, ref: project.default_branch)
          .execute(trigger_source, dry_run: true, content: content, variables_attributes: variables_attributes)
          .payload
      end

      it 'is valid' do
        expect(pipeline.status).to eq('created')
        expect(pipeline.yaml_errors).to be nil
      end
    end

    context 'with default master pipeline' do
      let(:variables_attributes) { gitlab_com_variables_attributes_base }

      # Test: remove rules from .rails:rules:setup-test-env
      it_behaves_like 'master pipeline', :push
    end

    context 'with scheduled nightly' do
      let(:variables_attributes) do
        [
          *gitlab_com_variables_attributes_base,
          { key: 'SCHEDULE_TYPE', value: 'nightly' }
        ]
      end
      # .if-default-branch-schedule-nightly
      # included in .qa:rules:package-and-test-ce
      # used by e2e:package-and-test-ce
      # needs e2e-test-pipeline-generate
      # has rule .qa:rules:determine-e2e-tests

      # Test: I can remove this rule from .qa:rules:determine-e2e-tests
      # - <<: *if-dot-com-gitlab-org-schedule
      #   allow_failure: true
      it_behaves_like 'master pipeline', :schedule
    end

    context 'with scheduled maintenance' do
      let(:variables_attributes) do
        [
          *gitlab_com_variables_attributes_base,
          { key: 'SCHEDULE_TYPE', value: 'maintenance' }
        ]
      end
      # .if-default-branch-schedule-nightly
      # included in .qa:rules:package-and-test-ce
      # used by e2e:package-and-test-ce
      # needs e2e-test-pipeline-generate
      # has rule .qa:rules:determine-e2e-tests

      # Test: I can remove this rule from .qa:rules:determine-e2e-tests
      # - <<: *if-dot-com-gitlab-org-schedule
      #   allow_failure: true
      it_behaves_like 'master pipeline', :schedule
    end
  end

  context 'MR pipeline' do
    let(:mr_pipeline_variables_attributes_base) do
      [
        *gitlab_com_variables_attributes_base,
        { key: 'CI_MERGE_REQUEST_EVENT_TYPE', value: 'merged_result' },
        { key: 'CI_COMMIT_BRANCH', value: project.default_branch }
      ]
    end

    let(:source_branch) { "feature_branch_ci_#{SecureRandom.uuid}" }

    let(:merge_request) do
      create(:merge_request,
        source_project: project,
        source_branch: source_branch,
        target_project: project,
        target_branch: project.default_branch
      )
    end

    shared_examples 'merge request pipeline' do |trigger_source|
      subject(:pipeline) do
        Ci::CreatePipelineService.new(
          project,
          user,
          ref: project.default_branch
        ).execute(:push, dry_run: true, merge_request: merge_request, variables_attributes: variables_attributes)
        .payload
      end


      it 'is valid' do
        expect(pipeline.status).to eq('created')
        expect(pipeline.yaml_errors).to be nil
      end
    end

    context 'when MR labeled with pipeline:run-all-rspec' do
      let(:variables_attributes) do
        [
          *mr_pipeline_variables_attributes_base,
          { key: 'CI_MERGE_REQUEST_LABELS', value: 'pipeline:run-all-rspec' }
        ]
      end

      # Test: remove the following rules from `.frontend:rules:default-frontend-jobs`:
      # - <<: *if-merge-request-labels-run-all-rspec
      it_behaves_like 'merge request pipeline'
    end
  end

  # context 'with MR updating keeps/* labeled with pipeline:run-all-rspec' do
  #   let(:source_branch) { "feature_branch_ci_#{SecureRandom.uuid}" }
  #   let(:label) { create(:label, project: project, title: 'pipeline:run-all-rspec') }

  #   let(:merge_request) do
  #     create(:labeled_merge_request,
  #       source_project: project,
  #       source_branch: source_branch,
  #       target_project: project,
  #       target_branch: project.default_branch,
  #       labels: [label]
  #     )
  #   end

  #   let(:variables_attributes) do
  #     [
  #       *gitlab_com_variables_attributes_base,
  #       { key: 'CI_MERGE_REQUEST_EVENT_TYPE', value: 'merged_result' },
  #       { key: 'CI_COMMIT_BRANCH', value: project.default_branch }
  #     ]
  #   end

  #   # add file in keeps/
  #   let(:commit_action) { { action: :create, file_path: 'keeps/quarantine_flaky_tests.rb', content: Time.now.to_s } }

  #   subject(:pipeline) do
  #     Ci::CreatePipelineService.new(
  #       project,
  #       user,
  #       ref: project.default_branch,
  #       variables_attributes: variables_attributes
  #     ).execute(:push, dry_run: true, merge_request: merge_request)
  #     .payload
  #   end

  #   before do
  #     project.repository.commit_files(
  #       user,
  #       branch_name: source_branch,
  #       message: 'change keeps',
  #       actions: [commit_action]
  #     )
  #   end

  #   it 'does not return any yaml error' do
  #     #  rspec-all frontend_fixture has the `.frontend:rules:frontend_fixture` rule

  #     # .frontend:rules:frontend_fixture:
  #     # rules:
  #     #   # From .frontend:rules:default-frontend-jobs
  #     #   - <<: *if-merge-request-labels-pipeline-expedite
  #     #     when: never
  #     #   - <<: *if-fork-merge-request
  #     #     changes: *code-backstage-patterns
  #     #   - if: '$ENABLE_RSPEC_FRONTEND_FIXTURE == "true"'
  #     #   - <<: *if-merge-request-labels-run-all-rspec
  #     #   # From .frontend:rules:jest
  #     #   - <<: *if-automated-merge-request
  #     #     changes: *code-backstage-patterns
  #     #   - <<: *if-security-merge-request
  #     #     changes: *code-backstage-patterns
  #     #   - <<: *if-merge-request-labels-run-all-jest
  #     #   - <<: *if-merge-request-labels-frontend-and-feature-flag
  #     #   - <<: *if-merge-request
  #     #     changes: *frontend-dependency-patterns
  #     #   - <<: *if-merge-request
  #     #     changes: [".gitlab/ci/frontend.gitlab-ci.yml"]
  #     #   # From .frontend:rules:jest-snapshot-vue3
  #     #   - <<: *if-merge-request
  #     #     changes: [".gitlab/ci/rules.gitlab-ci.yml", ".gitlab/ci/frontend.gitlab-ci.yml"]
  #     #   # Rules for `jest predictive` jobs
  #     #   - <<: *if-merge-request-not-approved
  #     #     changes: *frontend-predictive-patterns
  #     #   - <<: *if-merge-request-not-approved
  #     #     when: never
  #     #   # From .frontend:rules:default-frontend-jobs
  #     #   - <<: *if-default-refs
  #     #     changes: *code-backstage-patterns

  #     #  it  needs `retrieve-frontend-fixtures`,
  #     # `retrieve-frontend-fixtures` has the `.frontend:rules:default-frontend-jobs` rule

  #     # .frontend:rules:default-frontend-jobs:
  #     # rules:
  #     #   - <<: *if-merge-request-labels-pipeline-expedite
  #     #     when: never
  #     #   - if: '$ENABLE_JEST_INTEGRATION == "true"'
  #     #   - if: '$ENABLE_RSPEC_FRONTEND_FIXTURE == "true"'
  #     #   - if: '$ENABLE_ESLINT == "true"'
  #     #   - if: '$ENABLE_COMPILE_STORYBOOK == "true"'
  #     #   - if: '$ENABLE_GRAPHQL_SCHEMA_DUMP == "true"'
  #     #   - if: '$ENABLE_GENERATE_APOLLO_GRAPHQL_SCHEMA == "true"'
  #     #   - <<: *if-merge-request-labels-run-all-rspec
  #     #   - <<: *if-merge-request-labels-frontend-and-feature-flag
  #     #   - <<: *if-default-refs
  #     #     changes: *code-backstage-patterns

  #     # Test: remove the following rules from `.frontend:rules:default-frontend-jobs`:
  #     #   - <<: *if-default-refs
  #     #     changes: *code-backstage-patterns

  #     expect(pipeline.yaml_errors).to be nil
  #   end
  # end

  # context 'with jobs that need `setup-test-env`' do
  # Not pursuing this idea right now, the lint endpoint has a YAML size limit.
  # We will get the following error:
  #  "`.gitlab/ci/rules.gitlab-ci.yml`: The parsed YAML is too big"
  # if the YAML size is exceeding that limit.

  # let(:merged_yaml_raw) { pipeline_service_response_payload.config_metadata.try(:[], :merged_yaml) }
  # let(:loaded_yaml) { YAML.load(merged_yaml_raw, aliases: true) }
  # let(:needed_job_name) { 'setup-test-env' }
  # let(:jobs) { build_jobs_from_yaml(loaded_yaml, branch_name) }

  # it 'match rules of `setup-test-env`' do
  #   jobs = build_jobs_from_yaml(loaded_yaml, branch_name)

  #   needed_job = jobs.find { |j| j.name == needed_job_name }

  #   dependent_jobs_with_unmatched_rules = []

  #   needed_job.dependent_jobs(jobs).each do |dependent_job|
  #     unmatched_rules = dependent_job.rules - needed_job.rules

  #     dependent_jobs_with_unmatched_rules.push(dependent_job.name) if unmatched_rules.any?
  #   end

  #   dependent_jobs_with_unmatched_rules.each do |job_name|
  #     puts job_name
  #   end
  # end
  # end
end
