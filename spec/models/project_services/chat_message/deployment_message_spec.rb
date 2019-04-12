# frozen_string_literal: true

require 'spec_helper'

describe ChatMessage::DeploymentMessage do
  describe '#pretext' do
    it 'returns a message with the data returned by the deployment data builder' do
      environment = build(:environment, name: "myenvironment")
      deployment = build(:deployment, status: :success, environment: environment)
      deployable = deployment.deployable
      job_url = Gitlab::Routing.url_helpers.project_job_url(deployable.project, deployable)
      id = deployable.id

      data = Gitlab::DataBuilder::Deployment.build(deployment)
      message = ChatMessage::DeploymentMessage.new(data)

      expect(message.pretext).to eq("Deploy to myenvironment succeeded (<#{job_url}|Job ##{id}>)")
    end

    it 'returns a message for a successful deployment' do
      data = {
        status: 'success',
        deployable_id: 2,
        deployable_url: 'http://example.com/jobs/2',
        environment: 'production'
      }

      message = ChatMessage::DeploymentMessage.new(data)

      expect(message.pretext).to eq('Deploy to production succeeded (<http://example.com/jobs/2|Job #2>)')
    end

    it 'returns a message for a failed deployment' do
      data = {
        status: 'failed',
        deployable_id: 2,
        deployable_url: 'http://example.com/jobs/2',
        environment: 'production'
      }

      message = ChatMessage::DeploymentMessage.new(data)

      expect(message.pretext).to eq('Deploy to production failed (<http://example.com/jobs/2|Job #2>)')
    end

    it 'returns a message for a canceled deployment' do
      data = {
        status: 'canceled',
        deployable_id: 2,
        deployable_url: 'http://example.com/jobs/2',
        environment: 'production'
      }
      message = ChatMessage::DeploymentMessage.new(data)

      expect(message.pretext).to eq('Deploy to production canceled (<http://example.com/jobs/2|Job #2>)')
    end

    it 'returns a message for a deployment to another environment' do
      data = {
        status: 'success',
        deployable_id: 2,
        deployable_url: 'http://example.com/jobs/2',
        environment: 'staging'
      }

      message = ChatMessage::DeploymentMessage.new(data)

      expect(message.pretext).to eq('Deploy to staging succeeded (<http://example.com/jobs/2|Job #2>)')
    end

    it 'returns a message for a deployment with a different job url and job id' do
      data = {
        status: 'success',
        deployable_id: 5,
        deployable_url: 'http://www.example.com/things/5',
        environment: 'staging'
      }

      message = ChatMessage::DeploymentMessage.new(data)

      expect(message.pretext).to eq('Deploy to staging succeeded (<http://www.example.com/things/5|Job #5>)')
    end
  end
end
