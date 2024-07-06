# frozen_string_literal: true

require 'spec_helper'
require_relative '../../tooling/danger/ci_jobs_dependency_validation'

RSpec.describe 'ci jobs dependency', feature_category: :tooling do
  include Tooling::Danger::CiJobsDependencyValidation

  let(:group) { create(:group, path: 'gitlab-org') }
  let(:project) { create(:project, :empty_repo, group: group, path: "gitlab") }
  let(:user) { create(:user) }
  let(:branch_name) { 'master' }

  let(:content) do
    project.repository.blob_at(branch_name, '.gitlab-ci.yml').data
  end

  let(:pipeline_service_response_payload_default) do
    Ci::CreatePipelineService
      .new(project, user, ref: branch_name)
      .execute(:push, dry_run: true, content: content)
      .payload
  end

  let(:scheduled_pipelines_attr) { { 'CI_PIPELINE_SOURCE' => 'schedule', 'SCHEDULE_TYPE' => 'maintenance' } }

  let(:pipeline_service_response_payload_scheduled_pipeline) do
    Ci::CreatePipelineService
      .new(project, user, ref: branch_name)
      .execute(:push, dry_run: true, content: content, variables_attributes: scheduled_pipelines_attr)
      .payload
  end

  let(:merged_yaml_raw) { pipeline_service_response_payload.config_metadata.try(:[], :merged_yaml) }
  let(:loaded_yaml) { YAML.load(merged_yaml_raw, aliases: true) }

  def read_file(file)
    content = File.read(file)

    fake_job = <<~YAML
    .ignore:
      script: echo ok
    YAML
    # We fake CI_SERVER_* to be `gitlab.com` so `component:` does not work
    content = fake_job if file.end_with?('.yml') && %r{^\s*- component:.*CI_SERVER_}.match?(content)

    content
  end

  def sync_files(project, user, branch_name, files:)
    actions = []

    entries = project.repository.tree(branch_name, recursive: true).entries
    entries.map! { |e| e.dir? ? project.repository.tree(branch_name, e.path, recursive: true).entries : e }
    current_files = entries.flatten.select(&:file?).map(&:path).uniq

    # Delete old
    actions.concat (current_files - files).map { |file| { action: :delete, file_path: file } }
    # Add new
    actions.concat (files - current_files).map { |file| { action: :create, file_path: file, content: read_file(file) } }

    # Update changed
    (current_files & files).each do |file|
      content = read_file(file)
      if content != project.repository.blob_data_at(branch_name, file)
        actions << { action: :update, file_path: file, content: content }
      end
    end

    if actions.any?
      changes = actions.group_by { |a| a[:action] }.transform_values { |values| values.pluck(:file_path) }

      puts "Syncing files to project"
      changes.each do |action, paths|
        puts "#{action}: #{paths}"
      end
      project.repository.commit_files(user, branch_name: branch_name, message: 'syncing', actions: actions)
    else
      puts "No file syncing needed"
    end
  end

  def seed_ci_files(project, user)
    branch = project.default_branch_or_main
    files = Dir.glob("{.gitlab-ci.yml,.gitlab/**/*.yml}")

    sync_files(project, user, branch, files: files)
  end

  def fake_gitlab_com
    load "config/settings.rb"
    Settings['gitlab']['host'] = "gitlab.com"
    Settings['gitlab']['port'] = 80
    load "config/initializers/1_settings.rb"
  end

  ## This is the start of the test
  before do
    WebMock.allow_net_connect!
    fake_gitlab_com

    project.add_developer(user)
    seed_ci_files(project, user)
  end

  after do
    webmock_enable!
  end

  context 'with jobs that need `setup-test-env`' do
    # let(:needed_job_name) { 'setup-test-env' }
    # let(:jobs) { build_jobs_from_yaml(loaded_yaml, branch_name) }

    it 'successfully creates pipeline service payload' do
      # We can get "`.gitlab/ci/rules.gitlab-ci.yml`: The parsed YAML is too big" if the YAML is too big
      expect(pipeline_service_response_payload.yaml_errors).to be nil
    end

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
  end

  context 'with scheduled maintenance pipeline' do
    it 'works' do
      expect(pipeline_service_response_payload_scheduled_pipeline.yaml_errors).to be nil
    end
  end
end
