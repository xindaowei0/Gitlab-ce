# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Graphql::Mcp::Tools::GetProjectIssuesTool, feature_category: :mcp_server do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project, :public) }
  let_it_be(:issue1) { create(:issue, project: project, title: 'Bug fix') }
  let_it_be(:issue2) { create(:issue, project: project, title: 'Feature request') }

  let(:params) do
    {
      project_path: project.full_path,
      limit: 20
    }
  end

  let(:tool) { described_class.new(current_user: user, params: params) }

  describe '#initialize' do
    it 'initializes with version 0.1.0 by default' do
      expect(tool.version).to eq('0.1.0')
    end

    context 'when version is specified' do
      let(:tool) { described_class.new(current_user: user, params: params, version: '0.1.0') }

      it 'uses the specified version' do
        expect(tool.version).to eq('0.1.0')
      end
    end
  end

  describe '.build_query_v0_1_0' do
    it 'returns a valid GraphQL query' do
      query = described_class.build_query_v0_1_0

      expect(query).to include('query(')
      expect(query).to include('$projectPath: ID!')
      expect(query).to include('project(fullPath: $projectPath)')
      expect(query).to include('issues(')
    end

    it 'includes all query parameters' do
      query = described_class.build_query_v0_1_0

      expect(query).to include('$iids: [String!]')
      expect(query).to include('$state: IssuableState')
      expect(query).to include('$labelName: [String!]')
      expect(query).to include('$assigneeUsernames: [String!]')
      expect(query).to include('$authorUsername: String')
      expect(query).to include('$milestoneTitle: [String!]')
      expect(query).to include('$first: Int')
    end

    it 'includes pagination info' do
      query = described_class.build_query_v0_1_0

      expect(query).to include('pageInfo')
      expect(query).to include('hasNextPage')
      expect(query).to include('hasPreviousPage')
      expect(query).to include('startCursor')
      expect(query).to include('endCursor')
    end

    it 'includes issue fields inline' do
      query = described_class.build_query_v0_1_0

      expect(query).to include('id')
      expect(query).to include('iid')
      expect(query).to include('title')
      expect(query).to include('description')
      expect(query).to include('state')
      expect(query).to include('webUrl')
      expect(query).to include('createdAt')
      expect(query).to include('updatedAt')
      expect(query).to include('closedAt')
      expect(query).to include('confidential')
    end

    it 'includes author fields' do
      query = described_class.build_query_v0_1_0

      expect(query).to include('author {')
      expect(query).to include('name')
      expect(query).to include('username')
      expect(query).to include('avatarUrl')
    end

    it 'includes assignees fields' do
      query = described_class.build_query_v0_1_0

      expect(query).to include('assignees {')
      expect(query).to include('nodes {')
    end

    it 'includes labels fields' do
      query = described_class.build_query_v0_1_0

      expect(query).to include('labels {')
      expect(query).to include('color')
    end

    it 'includes milestone fields' do
      query = described_class.build_query_v0_1_0

      expect(query).to include('milestone {')
      expect(query).to include('dueDate')
      expect(query).to include('startDate')
    end
  end

  describe '#graphql_operation' do
    it 'returns a valid GraphQL query' do
      expect(tool.graphql_operation).to include('query(')
      expect(tool.graphql_operation).to include('$projectPath: ID!')
      expect(tool.graphql_operation).to include('project(fullPath: $projectPath)')
      expect(tool.graphql_operation).to include('issues(')
    end

    it 'includes inline fields for issues' do
      expect(tool.graphql_operation).to include('id')
      expect(tool.graphql_operation).to include('iid')
      expect(tool.graphql_operation).to include('title')
      expect(tool.graphql_operation).to include('description')
      expect(tool.graphql_operation).to include('state')
    end

    it 'includes author fields' do
      expect(tool.graphql_operation).to include('author {')
      expect(tool.graphql_operation).to include('username')
      expect(tool.graphql_operation).to include('avatarUrl')
    end

    it 'includes assignees, labels, and milestone fields' do
      expect(tool.graphql_operation).to include('assignees {')
      expect(tool.graphql_operation).to include('labels {')
      expect(tool.graphql_operation).to include('milestone {')
    end

    it 'uses version-specific query structure' do
      operation = tool.graphql_operation

      # Verify it includes the main query elements
      expect(operation).to include('query(')
      expect(operation).to include('project(fullPath: $projectPath)')
      expect(operation).to include('pageInfo')
    end
  end

  describe '#operation_name' do
    it 'returns project' do
      expect(tool.operation_name).to eq('project')
    end
  end

  describe '#build_variables' do
    it 'builds variables with required fields' do
      variables = tool.build_variables

      expect(variables).to include(
        projectPath: project.full_path,
        first: 20
      )
    end

    it 'excludes nil values' do
      variables = tool.build_variables

      expect(variables).not_to have_key(:iids)
      expect(variables).not_to have_key(:state)
    end

    context 'with all filter parameters' do
      let(:params) do
        {
          project_path: project.full_path,
          iids: %w[1 2],
          state: 'opened',
          label_name: %w[bug feature],
          assignee_usernames: ['user1'],
          author_username: 'author1',
          milestone_title: ['v1.0'],
          limit: 10
        }
      end

      it 'includes all provided parameters' do
        variables = tool.build_variables

        expect(variables).to match(
          projectPath: project.full_path,
          iids: %w[1 2],
          state: 'opened',
          labelName: %w[bug feature],
          assigneeUsernames: ['user1'],
          authorUsername: 'author1',
          milestoneTitle: ['v1.0'],
          first: 10
        )
      end
    end

    context 'when limit is not provided' do
      let(:params) { { project_path: project.full_path } }

      it 'defaults to 20' do
        variables = tool.build_variables

        expect(variables[:first]).to eq(20)
      end
    end
  end

  describe 'version registration' do
    it 'registers version 0.1.0' do
      expect(described_class.available_versions).to include('0.1.0')
    end

    it 'has correct version metadata' do
      metadata = described_class.version_metadata('0.1.0')

      expect(metadata[:operation_name]).to eq('project')
      expect(metadata[:graphql_operation]).to be_present
    end
  end

  describe 'integration with McpToolBase' do
    it 'executes query with correct variables' do
      allow(GitlabSchema).to receive(:execute).and_call_original

      tool.execute

      expect(GitlabSchema).to have_received(:execute).with(
        anything,
        variables: hash_including(
          projectPath: project.full_path,
          first: 20
        ),
        context: hash_including(current_user: user)
      )
    end

    it 'uses version-specific GraphQL operation' do
      allow(GitlabSchema).to receive(:execute).and_call_original

      tool.execute

      expect(GitlabSchema).to have_received(:execute) do |operation, **_options|
        expect(operation).to include('author {')
        expect(operation).to include('project(fullPath: $projectPath)')
        expect(operation).to include('issues(')
      end
    end

    it 'returns issues data' do
      result = tool.execute

      expect(result[:isError]).to be(false)
      expect(result[:structuredContent]['issues']['nodes']).to be_an(Array)
    end

    context 'with filters' do
      let(:params) do
        {
          project_path: project.full_path,
          state: 'opened',
          label_name: ['bug'],
          limit: 10
        }
      end

      it 'includes filter parameters in variables' do
        allow(GitlabSchema).to receive(:execute).and_call_original

        tool.execute

        expect(GitlabSchema).to have_received(:execute).with(
          anything,
          variables: hash_including(
            state: 'opened',
            labelName: ['bug'],
            first: 10
          ),
          context: anything
        )
      end
    end

    context 'when project does not exist' do
      let(:params) { { project_path: 'nonexistent/project' } }

      it 'returns no data' do
        result = tool.execute

        expect(result[:isError]).to be(true)
        expect(result[:structuredContent]).to eq({})
        expect(result[:content][0][:text]).to eq("Operation returned no data")
      end
    end

    context 'when user lacks permission' do
      let_it_be(:private_project) { create(:project, :private) }
      let(:params) { { project_path: private_project.full_path } }

      it 'returns no data' do
        result = tool.execute

        expect(result[:isError]).to be(true)
      end
    end
  end

  describe 'base_variables' do
    it 'is a private method' do
      expect(tool.private_methods).to include(:base_variables)
    end

    it 'compacts nil values' do
      variables = tool.send(:base_variables)

      # Should not include keys with nil values
      expect(variables.values).not_to include(nil)
    end

    context 'with partial parameters' do
      let(:params) do
        {
          project_path: project.full_path,
          state: 'opened',
          limit: 15
        }
      end

      it 'only includes non-nil parameters' do
        variables = tool.send(:base_variables)

        expect(variables).to eq({
          projectPath: project.full_path,
          state: 'opened',
          first: 15
        })
      end
    end
  end
end
