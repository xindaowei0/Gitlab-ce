# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mcp::Tools::GraphqlGetProjectIssuesService, feature_category: :mcp_server do
  let(:service_name) { 'get_project_issues' }
  let(:current_user) { create(:user) }
  let_it_be(:project) { create(:project) }
  let_it_be(:project_path) { project.full_path }

  describe 'version registration' do
    it 'registers version 0.1.0' do
      expect(described_class.available_versions).to include('0.1.0')
    end

    it 'sets 0.1.0 as the latest version' do
      expect(described_class.latest_version).to eq('0.1.0')
    end

    describe 'version 0.1.0 metadata' do
      let(:metadata) { described_class.version_metadata('0.1.0') }

      it 'has a description' do
        expect(metadata[:description]).to eq('Retrieve multiple issues from a project with filtering options')
      end

      it 'has the correct input schema structure' do
        schema = metadata[:input_schema]

        expect(schema[:type]).to eq('object')
        expect(schema[:required]).to eq(['project_path'])
      end

      it 'defines project_path property' do
        properties = metadata[:input_schema][:properties]

        expect(properties[:project_path]).to include(
          type: 'string',
          description: 'Full path to the project (e.g., "gitlab-org/gitlab") or project ID'
        )
      end

      it 'defines iids property as array' do
        properties = metadata[:input_schema][:properties]

        expect(properties[:iids]).to include(
          type: 'array',
          description: 'Filter by specific issue IIDs (e.g., ["1", "5", "10"])'
        )
        expect(properties[:iids][:items]).to eq({ type: 'string' })
      end

      it 'defines state property with enum' do
        properties = metadata[:input_schema][:properties]

        expect(properties[:state]).to include(
          type: 'string',
          enum: %w[opened closed locked all]
        )
      end

      it 'defines label_name property as array' do
        properties = metadata[:input_schema][:properties]

        expect(properties[:label_name]).to include(type: 'array')
        expect(properties[:label_name][:items]).to eq({ type: 'string' })
      end

      it 'defines assignee_usernames property as array' do
        properties = metadata[:input_schema][:properties]

        expect(properties[:assignee_usernames]).to include(type: 'array')
        expect(properties[:assignee_usernames][:items]).to eq({ type: 'string' })
      end

      it 'defines author_username property' do
        properties = metadata[:input_schema][:properties]

        expect(properties[:author_username]).to include(type: 'string')
      end

      it 'defines milestone_title property' do
        properties = metadata[:input_schema][:properties]

        expect(properties[:milestone_title]).to include(type: 'string')
      end

      it 'defines limit property with constraints' do
        properties = metadata[:input_schema][:properties]

        expect(properties[:limit]).to include(
          type: 'integer',
          default: 20,
          minimum: 1,
          maximum: 100
        )
      end
    end
  end

  describe '#initialize' do
    context 'without version specified' do
      it 'initializes with latest version' do
        service = described_class.new(name: service_name)

        expect(service.version).to eq('0.1.0')
      end
    end

    context 'with version specified' do
      it 'initializes with specified version' do
        service = described_class.new(name: service_name, version: '0.1.0')

        expect(service.version).to eq('0.1.0')
      end
    end

    context 'with invalid version' do
      it 'raises ArgumentError' do
        expect do
          described_class.new(name: service_name, version: '99.0.0')
        end.to raise_error(ArgumentError, /Version 99.0.0 not found/)
      end
    end
  end

  describe '#description' do
    it 'returns the version description' do
      service = described_class.new(name: service_name)

      expect(service.description).to eq('Retrieve multiple issues from a project with filtering options')
    end
  end

  describe '#input_schema' do
    it 'returns the version input schema' do
      service = described_class.new(name: service_name)
      schema = service.input_schema

      expect(schema[:type]).to eq('object')
      expect(schema[:required]).to eq(['project_path'])
      expect(schema[:properties]).to have_key(:project_path)
    end
  end

  describe '#graphql_tool_class' do
    it 'returns the correct GraphQL tool class' do
      service = described_class.new(name: service_name)

      expect(service.send(:graphql_tool_class)).to eq(Gitlab::Graphql::Mcp::Tools::GetProjectIssuesTool)
    end
  end

  describe '#perform_0_1_0' do
    let(:service) { described_class.new(name: service_name, version: '0.1.0') }
    let(:arguments) { { project_path: project_path } }

    it 'calls execute_graphql_tool with arguments' do
      allow(service).to receive(:execute_graphql_tool)

      service.send(:perform_0_1_0, arguments)

      expect(service).to have_received(:execute_graphql_tool).with(arguments)
    end
  end

  describe '#perform_default' do
    let(:service) { described_class.new(name: service_name) }
    let(:arguments) { { project_path: project_path } }

    it 'delegates to perform_0_1_0' do
      allow(service).to receive(:perform_0_1_0)

      service.send(:perform_default, arguments)

      expect(service).to have_received(:perform_0_1_0).with(arguments)
    end
  end
end
