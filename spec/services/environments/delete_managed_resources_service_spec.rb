# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Environments::DeleteManagedResourcesService, feature_category: :deployment_management do
  let_it_be(:project) { create(:project) }
  let_it_be(:environment) { create(:environment, :stopped, project: project) }
  let_it_be(:agent) { create(:cluster_agent, project: project) }
  let_it_be(:build) { create(:ci_build, project: project) }

  let!(:managed_resource) do
    create(:managed_resource, project: project, environment: environment, cluster_agent: agent, build: build)
  end

  before do
    stub_licensed_features(agent_managed_resources: true)
  end

  describe '#execute' do
    subject(:execute) { described_class.new(environment).execute }

    it 'sets the status to :deleting and queues the deletion worker' do
      expect(Clusters::Agents::ManagedResources::DeleteWorker).to receive(:perform_async)
        .with(managed_resource.id).once.and_call_original

      expect(execute.status).to eq(:success)
      expect(managed_resource.reload.status).to eq('deleting')
    end

    shared_examples 'resources can not be deleted' do
      it 'does not attempt to delete resources' do
        expect(Clusters::Agents::ManagedResources::DeleteWorker).not_to receive(:perform_async)
        expect(execute.status).to eq(:error)
        expect(execute.message).to eq('Unable to delete resources')
      end
    end

    context 'when the environment is not stopped' do
      before do
        environment.update!(state: :available)
      end

      it_behaves_like 'resources can not be deleted'
    end

    context 'when there is no associated managed resource' do
      before do
        managed_resource.destroy!
      end

      it_behaves_like 'resources can not be deleted'
    end

    context 'when resource management is disabled' do
      before do
        stub_licensed_features(agent_managed_resources: false)
      end

      it_behaves_like 'resources can not be deleted'
    end

    context 'when the deletion strategy is not on_stop' do
      before do
        managed_resource.update!(deletion_strategy: :never)
      end

      it_behaves_like 'resources can not be deleted'
    end
  end
end
