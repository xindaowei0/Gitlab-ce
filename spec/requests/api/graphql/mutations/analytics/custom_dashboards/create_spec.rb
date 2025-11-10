# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Create a custom dashboard', feature_category: :custom_dashboards_foundation do
  include GraphqlHelpers

  let_it_be(:user) { create(:user) }
  let(:variables) do
    {
      organizationId: GitlabSchema.id_from_object(organization).to_s,
      name: "Quarterly Sales",
      description: "Revenue performance KPIs",
      config: { layout: "grid", widgets: [] }
    }
  end

  let(:mutation) do
    graphql_mutation(
      :create_custom_dashboard,
      variables,
      <<~QL
        dashboard {
          id
          name
          description
          config
        }
        errors
      QL
    )
  end

  let(:mutation_response) { graphql_mutation_response(:create_custom_dashboard) }
  let_it_be(:organization) { create(:organization) }

  before do
    create(:organization_user, :owner, organization: organization, user: user)
  end

  context 'when user is authorized' do
    it 'creates a dashboard' do
      expect do
        post_graphql_mutation(mutation, current_user: user)
      end.to change { ::Analytics::CustomDashboard.count }.by(1)

      expect(mutation_response['errors']).to be_empty
      expect(::Analytics::CustomDashboard.last.organization).to eq(organization)
    end
  end

  context 'when namespace and project are both provided' do
    let_it_be(:namespace) { create(:namespace) }
    let_it_be(:project) { create(:project) }

    before do
      variables[:namespaceId] = GitlabSchema.id_from_object(namespace).to_s
      variables[:projectId] = GitlabSchema.id_from_object(project).to_s
    end

    it 'returns an argument validation error' do
      post_graphql_mutation(mutation, current_user: user)
      expect_graphql_errors_to_include(/Provide either namespaceId.*projectId/i)
    end
  end
end
