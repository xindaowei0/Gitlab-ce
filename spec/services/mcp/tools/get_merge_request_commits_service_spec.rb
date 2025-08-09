# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mcp::Tools::GetMergeRequestCommitsService, feature_category: :mcp_server do
  let(:service) { described_class.new(name: 'get_merge_request_commits') }
  let(:oauth_token) { 'test_token_123' }

  describe '#description' do
    it 'returns the correct description' do
      expect(service.description).to eq('Get all commits associated with a merge request.')
    end
  end

  describe '#input_schema' do
    it 'returns the correct schema' do
      schema = service.input_schema

      expect(schema[:type]).to eq('object')
      expect(schema[:required]).to eq(%w[id merge_request_iid])
      expect(schema[:properties][:id][:type]).to eq('string')
      expect(schema[:properties][:merge_request_iid][:type]).to eq('integer')
    end
  end

  describe '#execute' do
    context 'with valid arguments' do
      let(:api_response) do
        instance_double(Gitlab::HTTP::Response, body: response_body, success?: success, code: response_code)
      end

      before do
        allow(Gitlab::HTTP).to receive(:get).and_return(api_response)
      end

      context 'with successful response' do
        let(:success) { true }
        let(:response_code) { 200 }
        let(:response_body) do
          [
            {
              'id' => 'abc123def456',
              'short_id' => 'abc123d',
              'title' => 'Add new feature',
              'message' => 'Add new feature\n\nThis commit adds a new feature to the application.',
              'author_name' => 'John Doe',
              'author_email' => 'john@example.com',
              'authored_date' => '2024-01-15T10:30:00.000+00:00',
              'committer_name' => 'John Doe',
              'committer_email' => 'john@example.com',
              'committed_date' => '2024-01-15T10:30:00.000+00:00',
              'web_url' => 'https://gitlab.com/test-project/-/commit/abc123def456'
            },
            {
              'id' => 'def456ghi789',
              'short_id' => 'def456g',
              'title' => 'Fix bug in validation',
              'message' => 'Fix bug in validation',
              'author_name' => 'Jane Smith',
              'author_email' => 'jane@example.com',
              'authored_date' => '2024-01-16T14:20:00.000+00:00',
              'committer_name' => 'Jane Smith',
              'committer_email' => 'jane@example.com',
              'committed_date' => '2024-01-16T14:20:00.000+00:00',
              'web_url' => 'https://gitlab.com/test-project/-/commit/def456ghi789'
            }
          ].to_json
        end

        let(:arguments) do
          { id: 'test-project', merge_request_iid: 10 }
        end

        it 'returns success response' do
          result = service.execute(oauth_token, arguments)

          expect(result[:isError]).to be false
          expect(result[:content].first[:type]).to eq('text')
          expect(result[:content].first[:text]).to eq('2 commits')
          expect(result[:structuredContent]).to be_an(Array)
          expect(result[:structuredContent].length).to eq(2)
          expect(result[:structuredContent].first['id']).to eq('abc123def456')
          expect(result[:structuredContent].first['title']).to eq('Add new feature')
          expect(result[:structuredContent].second['id']).to eq('def456ghi789')
          expect(result[:structuredContent].second['title']).to eq('Fix bug in validation')
        end

        it 'makes request with correct URL' do
          service.execute(oauth_token, arguments)

          expect(Gitlab::HTTP).to have_received(:get).with(
            "#{Gitlab.config.gitlab.url}/api/v4/projects/test-project/merge_requests/10/commits", anything
          )
        end
      end

      context 'with project ID that needs encoding' do
        let(:success) { true }
        let(:response_code) { 200 }
        let(:response_body) { [].to_json }
        let(:arguments) do
          { id: 'gitlab-org/gitlab', merge_request_iid: 123456 }
        end

        it 'URL encodes the project ID' do
          service.execute(oauth_token, arguments)

          expect(Gitlab::HTTP).to have_received(:get).with(
            "#{Gitlab.config.gitlab.url}/api/v4/projects/gitlab-org%2Fgitlab/merge_requests/123456/commits", anything
          )
        end
      end

      context 'with empty commits response' do
        let(:success) { true }
        let(:response_code) { 200 }
        let(:response_body) { [].to_json }
        let(:arguments) do
          { id: 'test-project', merge_request_iid: 10 }
        end

        it 'returns success response with empty array' do
          result = service.execute(oauth_token, arguments)

          expect(result[:isError]).to be false
          expect(result[:content].first[:text]).to eq('0 commits')
          expect(result[:structuredContent]).to eq([])
        end
      end
    end

    context 'with missing required field' do
      let(:arguments) { { id: 'test-project' } }

      it 'returns validation error' do
        result = service.execute(oauth_token, arguments)

        expect(result[:isError]).to be true
        expect(result[:content].first[:text]).to include('merge_request_iid is missing')
      end
    end
  end
end
