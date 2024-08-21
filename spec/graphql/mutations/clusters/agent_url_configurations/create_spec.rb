# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Clusters::AgentUrlConfigurations::Create, feature_category: :deployment_management do
  include GraphqlHelpers

  let_it_be(:cluster_agent) { create(:cluster_agent) }
  let_it_be(:current_user) { create(:user) }

  subject(:mutation) { described_class.new(object: nil, context: query_context, field: nil) }

  specify { expect(described_class).to require_graphql_authorizations(:create_cluster) }

  describe '#resolve' do
    let(:url) { 'grpcs://localhost:1111' }

    subject(:mutate) { mutation.resolve(cluster_agent_id: cluster_agent.to_global_id, url: url) }

    context 'when receptive agents are enabled' do
      before do
        stub_application_setting(receptive_cluster_agents_enabled: true)
      end

      context 'without permissions' do
        it 'raises an error if the resource is not accessible to the user' do
          expect { mutate }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)
        end
      end

      context 'with user permissions' do
        before do
          cluster_agent.project.add_maintainer(current_user)
        end

        it 'creates a new URL configuration', :aggregate_failures do
          expect { mutate }.to change { ::Clusters::Agents::UrlConfiguration.count }.by(1)
          expect(mutate[:errors]).to eq([])
        end

        it 'returns URL configuration information', :aggregate_failures do
          cfg = mutate[:url_configuration]

          expect(cfg.url).to eq(url)
        end

        context 'when the agent URL configuration limit is reached' do
          before do
            create(:cluster_agent_url_configuration, agent: cluster_agent)
          end

          it 'raises an error' do
            expect { mutate }.not_to change { ::Clusters::Agents::UrlConfiguration.count }
            expect(mutate[:errors]).to eq(["URL configuration already exists for this agent"])
          end
        end
      end
    end

    context 'when receptive agents are disabled' do
      before do
        stub_application_setting(receptive_cluster_agents_enabled: false)
        cluster_agent.project.add_maintainer(current_user)
      end

      it 'raises an error' do
        expect { mutate }.not_to change { ::Clusters::Agents::UrlConfiguration.count }
        expect(mutate[:errors]).to eq(["Receptive agents are disabled for this GitLab instance"])
      end
    end
  end
end
