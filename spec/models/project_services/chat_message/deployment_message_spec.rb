# frozen_string_literal: true

require 'spec_helper'

describe ChatMessage::DeploymentMessage do
  describe '#pretext' do
    it 'returns a message with the data returned by the deployment data builder' do
      environment = create(:environment, name: "myenvironment")
      project = create(:project, :repository)
      commit = project.commit('HEAD')
      deployment = create(:deployment, status: :success, environment: environment, project: project, sha: commit.sha)
      deployable = deployment.deployable
      job_url = Gitlab::Routing.url_helpers.project_job_url(deployable.project, deployable)
      id = deployable.id

      data = Gitlab::DataBuilder::Deployment.build(deployment)
      message = described_class.new(data)

      expect(message.pretext).to eq("Deploy to myenvironment succeeded (<#{job_url}|Job ##{id}>)")
    end

    it 'returns a message for a successful deployment' do
      data = {
        status: 'success',
        deployable_id: 2,
        deployable_url: 'http://example.com/jobs/2',
        environment: 'production'
      }

      message = described_class.new(data)

      expect(message.pretext).to eq('Deploy to production succeeded (<http://example.com/jobs/2|Job #2>)')
    end

    it 'returns a message for a failed deployment' do
      data = {
        status: 'failed',
        deployable_id: 2,
        deployable_url: 'http://example.com/jobs/2',
        environment: 'production'
      }

      message = described_class.new(data)

      expect(message.pretext).to eq('Deploy to production failed (<http://example.com/jobs/2|Job #2>)')
    end

    it 'returns a message for a canceled deployment' do
      data = {
        status: 'canceled',
        deployable_id: 2,
        deployable_url: 'http://example.com/jobs/2',
        environment: 'production'
      }
      message = described_class.new(data)

      expect(message.pretext).to eq('Deploy to production canceled (<http://example.com/jobs/2|Job #2>)')
    end

    it 'returns a message for a deployment to another environment' do
      data = {
        status: 'success',
        deployable_id: 2,
        deployable_url: 'http://example.com/jobs/2',
        environment: 'staging'
      }

      message = described_class.new(data)

      expect(message.pretext).to eq('Deploy to staging succeeded (<http://example.com/jobs/2|Job #2>)')
    end

    it 'returns a message for a deployment with a different job url and job id' do
      data = {
        status: 'success',
        deployable_id: 5,
        deployable_url: 'http://www.example.com/things/5',
        environment: 'staging'
      }

      message = described_class.new(data)

      expect(message.pretext).to eq('Deploy to staging succeeded (<http://www.example.com/things/5|Job #5>)')
    end
  end

  describe '#attachments' do
    def deployment_data(params)
      {
        object_kind: "deployment",
        status: "success",
        deployable_id: 3,
        deployable_url: "deployable_url",
        environment: "sandbox",
        project: {
          name: "greatproject",
          web_url: "project_web_url",
          path_with_namespace: "project_path_with_namespace"
        },
        user: {
          name: "Jane Person",
          username: "jane"
        },
        short_sha: "12345678",
        commit_url: "commit_url"
      }.merge(params)
    end

    it 'returns attachments with the data returned by the deployment data builder' do
      user = create(:user, name: "John Smith", username: "smith")
      namespace = create(:namespace, name: "myspace")
      project = create(:project, :repository, namespace: namespace, name: "myproject")
      commit = project.commit('HEAD')
      environment = create(:environment, name: "myenvironment", project: project)
      deployment = create(:deployment, status: :success, environment: environment, project: project, user: user, sha: commit.sha)
      deployable = deployment.deployable
      job_url = Gitlab::Routing.url_helpers.project_job_url(deployable.project, deployable)
      project_url = project.web_url
      id = deployable.id
      short_sha = deployment.short_sha
      commit_url = Gitlab::UrlBuilder.build(deployment.commit)

      data = Gitlab::DataBuilder::Deployment.build(deployment)
      message = described_class.new(data)

      expect(message.attachments).to eq([{
        text: "[myspace/myproject](#{project_url}): Deploy to myenvironment succeeded\n[Job ##{id}](#{job_url}), SHA [#{short_sha}](#{commit_url}), by John Smith (smith)",
        color: "good"
      }])
    end

    it 'returns attachments for a failed deployment' do
      data = deployment_data(status: 'failed')

      message = described_class.new(data)

      expect(message.attachments).to eq([{
        text: "[project_path_with_namespace](project_web_url): Deploy to sandbox failed\n[Job #3](deployable_url), SHA [12345678](commit_url), by Jane Person (jane)",
        color: "danger"
      }])
    end

    it 'returns attachments for a canceled deployment' do
      data = deployment_data(status: 'canceled')

      message = described_class.new(data)

      expect(message.attachments).to eq([{
        text: "[project_path_with_namespace](project_web_url): Deploy to sandbox canceled\n[Job #3](deployable_url), SHA [12345678](commit_url), by Jane Person (jane)",
        color: "warning"
      }])
    end
  end
end
