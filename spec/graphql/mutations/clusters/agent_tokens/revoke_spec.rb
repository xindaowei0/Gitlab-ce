# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mutations::Clusters::AgentTokens::Revoke, feature_category: :api do
  include GraphqlHelpers
  let(:query) { GraphQL::Query.new(empty_schema, document: nil, context: {}, variables: {}) }
  let(:context) { GraphQL::Query::Context.new(query: query, values: { current_user: user }) }
  let_it_be(:token) { create(:cluster_agent_token) }
  let_it_be(:user) { create(:user) }

  let(:mutation) do
    described_class.new(
      object: double,
      context: context,
      field: double
    )
  end

  it { expect(described_class.graphql_name).to eq('ClusterAgentTokenRevoke') }
  it { expect(described_class).to require_graphql_authorizations(:admin_cluster) }

  describe '#resolve' do
    let(:global_id) { token.to_global_id }

    subject { mutation.resolve(id: global_id) }

    context 'user does not have permission' do
      it 'does not revoke the token' do
        expect { subject }.to raise_error(Gitlab::Graphql::Errors::ResourceNotAvailable)

        expect(token.reload).not_to be_revoked
      end
    end

    context 'user has permission' do
      before do
        token.agent.project.add_maintainer(user)
      end

      it 'revokes the token' do
        subject

        expect(token.reload).to be_revoked
      end
    end
  end
end
