require 'spec_helper'

describe Gitlab::DataBuilder::Deployment do
  describe '.build' do
    it 'returns the object kind for a deployment' do
      deployment = build(:deployment)

      data = Gitlab::DataBuilder::Deployment.build(deployment)

      expect(data[:object_kind]).to eq('deployment')
    end

    it 'returns data for the given build' do
      environment = build(:environment, name: "somewhere")
      deployment = build(:deployment, status: :failed, environment: environment)
      deployable = deployment.deployable
      expected_url = Gitlab::Routing.url_helpers.project_job_url(deployable.project, deployable)

      data = Gitlab::DataBuilder::Deployment.build(deployment)

      expect(data[:status]).to eq('failed')
      expect(data[:environment]).to eq("somewhere")
      expect(data[:deployable_url]).to eq(expected_url)
      expect(data[:deployable_id]).to eq(deployable.id)
    end
  end
end
