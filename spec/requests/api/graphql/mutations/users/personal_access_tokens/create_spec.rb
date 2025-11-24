# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Create personal access token with granular scopes', feature_category: :permissions do
  include GraphqlHelpers

  let_it_be(:current_user) { create(:user, :with_namespace) }
  let_it_be(:group) { create(:group, developers: [current_user]) }
  let_it_be(:project) { create(:project, developers: [current_user]) }

  let(:input) do
    {
      'name' => 'My Token',
      'granularScopes' => [granular_scope_input]
    }
  end

  let_it_be(:token) do
    { personal_access_token: create(:personal_access_token, user: current_user, scopes: %w[api]) }
  end

  let(:mutation) { graphql_mutation(:personalAccessTokenCreate, input) }
  let(:mutation_request) { post_graphql_mutation(mutation, current_user:, token:) }

  subject(:mutation_response) { graphql_mutation_response(:personalAccessTokenCreate) }

  shared_examples 'creates a personal access token and granular scopes with correct attributes' do
    specify do
      expect { mutation_request }.to change { current_user.personal_access_tokens.count }.by(1)

      expect(graphql_errors).to be_nil

      created_token = current_user.personal_access_tokens.last
      expect(created_token).to be_granular
      expect(created_token.granular_scopes.count).to eq(expected_granular_scope_attrs.size)

      expect(created_token.granular_scopes.map(&:attributes)).to include(
        *expected_granular_scope_attrs.map { |attrs| a_hash_including(attrs) }
      )
    end
  end

  context 'with user permissions' do
    it_behaves_like 'creates a personal access token and granular scopes with correct attributes' do
      let(:granular_scope_input) { { 'access' => 'USER', 'permissions' => ['read_job'] } }
      let(:expected_granular_scope_attrs) do
        [{ 'access' => 'user', 'namespace_id' => nil, 'permissions' => ['read_job'] }]
      end
    end
  end

  context 'with instance permissions' do
    it_behaves_like 'creates a personal access token and granular scopes with correct attributes' do
      let(:granular_scope_input) { { 'access' => 'INSTANCE', 'permissions' => ['read_job'] } }
      let(:expected_granular_scope_attrs) do
        [{ 'access' => 'instance', 'namespace_id' => nil, 'permissions' => ['read_job'] }]
      end
    end
  end

  context 'with permissions for the user\'s personal projects' do
    it_behaves_like 'creates a personal access token and granular scopes with correct attributes' do
      let(:granular_scope_input) { { 'access' => 'PERSONAL_PROJECTS', 'permissions' => ['read_job'] } }
      let(:expected_granular_scope_attrs) do
        [{ 'access' => 'personal_projects', 'namespace_id' => current_user.namespace.id,
           'permissions' => ['read_job'] }]
      end
    end
  end

  context 'with permissions for all memberships of the user' do
    it_behaves_like 'creates a personal access token and granular scopes with correct attributes' do
      let(:granular_scope_input) { { 'access' => 'ALL_MEMBERSHIPS', 'permissions' => ['read_job'] } }
      let(:expected_granular_scope_attrs) do
        [{ 'access' => 'all_memberships', 'namespace_id' => nil, 'permissions' => ['read_job'] }]
      end
    end
  end

  context 'with permissions for selected memberships of the user' do
    it_behaves_like 'creates a personal access token and granular scopes with correct attributes' do
      let(:granular_scope_input) do
        { 'access' => 'SELECTED_MEMBERSHIPS', 'permissions' => ['read_job'],
          'resource_ids' => [group.to_global_id.to_s, project.to_global_id.to_s] }
      end

      let(:expected_granular_scope_attrs) do
        [
          { 'access' => 'selected_memberships', 'namespace_id' => group.id, 'permissions' => ['read_job'] },
          { 'access' => 'selected_memberships', 'namespace_id' => project.project_namespace.id,
            'permissions' => ['read_job'] }
        ]
      end
    end
  end

  context 'with multiple granularScopes input' do
    it_behaves_like 'creates a personal access token and granular scopes with correct attributes' do
      let(:input) do
        {
          'name' => 'My Token',
          'granularScopes' => granular_scope_inputs
        }
      end

      let(:granular_scope_inputs) do
        [
          { 'access' => 'INSTANCE', 'permissions' => ['retry_job'] },
          { 'access' => 'USER', 'permissions' => ['play_job'] },
          { 'access' => 'SELECTED_MEMBERSHIPS', 'permissions' => ['read_job'],
            'resource_ids' => [group.to_global_id.to_s, project.to_global_id.to_s] }
        ]
      end

      let(:expected_granular_scope_attrs) do
        [
          { 'access' => 'instance', 'namespace_id' => nil, 'permissions' => ['retry_job'] },
          { 'access' => 'user', 'namespace_id' => nil, 'permissions' => ['play_job'] },
          { 'access' => 'selected_memberships', 'namespace_id' => group.id, 'permissions' => ['read_job'] },
          { 'access' => 'selected_memberships', 'namespace_id' => project.project_namespace.id,
            'permissions' => ['read_job'] }
        ]
      end
    end
  end

  context 'when granular scopes include groups or projects the user is not a member of' do
    let(:other_group) { create(:group) }
    let(:granular_scope_input) do
      { 'access' => 'SELECTED_MEMBERSHIPS', 'permissions' => ['read_job'],
        'resource_ids' => [other_group.to_global_id.to_s] }
    end

    it 'returns an error' do
      expect { mutation_request }.not_to change { current_user.personal_access_tokens.count }

      expect_graphql_errors_to_include("Current user is not a member of #{other_group.full_path}.")
    end
  end

  context 'when the granular_personal_access_tokens feature flag is disabled' do
    let(:granular_scope_input) { { 'access' => 'USER', 'permissions' => ['read_job'] } }

    before do
      stub_feature_flags(granular_personal_access_tokens: false)
    end

    it 'returns a resource not available error' do
      expect { mutation_request }.not_to change { current_user.personal_access_tokens.count }

      expect_graphql_errors_to_include("`granular_personal_access_tokens` feature flag is disabled.")
    end
  end
end
