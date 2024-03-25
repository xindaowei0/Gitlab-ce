# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'container repository manifest', feature_category: :container_registry do
  include_context 'container registry client stubs'

  include GraphqlHelpers

  let_it_be_with_reload(:project) { create(:project) }
  let_it_be_with_reload(:container_repository) { create(:container_repository, project: project) }

  let(:query) do
    graphql_query_for(
      'containerRepositoryManifest',
      { repository_id: container_repository_global_id, reference: 'latest' },
      all_graphql_fields_for('ContainerRepositoryManifest')
    )
  end

  let(:user) { project.first_owner }
  let(:variables) { {} }
  let(:container_repository_global_id) { container_repository.to_global_id.to_s }
  let(:container_repository_manifest_response) { graphql_data['containerRepositoryManifest'] }

  let(:expected_payload) { "{\"digest\":\"sha256:abcdef\"}" }
  let(:expected_response) do
    {
      "payload" => expected_payload,
      "userPermissions" => { "destroyContainerRepository" => true }
    }
  end

  before do
    stub_container_registry_config(enabled: true)
  end

  subject(:graphql_query) { get_graphql(query, current_user: user, variables: variables) }

  it_behaves_like 'a working graphql query' do
    before do
      allow_next_instance_of(ContainerRegistry::Client) do |client|
        allow(client).to receive(:repository_manifest).and_return(expected_payload)
      end

      graphql_query
    end

    it 'matches the JSON schema' do
      expect(container_repository_manifest_response).to match(expected_response)
    end
  end
end
