# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Mcp::Tools::GetMergeRequestChangesService, feature_category: :mcp_server do
  let(:service) { described_class.new(name: 'get_merge_request_changes') }
  let(:oauth_token) { 'test_token_123' }

  describe '#description' do
    it 'returns the correct description' do
      expect(service.description).to eq('Get information about the merge request including its files and changes.')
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
              'old_path' => 'app/models/user.rb',
              'new_path' => 'app/models/user.rb',
              'a_mode' => '100644',
              'b_mode' => '100644',
              'new_file' => false,
              'renamed_file' => false,
              'deleted_file' => false,
              'diff' => "@@ -1,4 +1,4 @@\n class User\n-  attr_accessor :name\n+  attr_accessor :name, :email\n end"
            },
            {
              'old_path' => 'spec/models/user_spec.rb',
              'new_path' => 'spec/models/user_spec.rb',
              'a_mode' => '100644',
              'b_mode' => '100644',
              'new_file' => false,
              'renamed_file' => false,
              'deleted_file' => false,
              'diff' => "@@ -1,3 +1,5 @@\n describe User do\n+  it 'has email' do\n+  end\n   it 'has name' do"
            },
            {
              'old_path' => nil,
              'new_path' => 'README.md',
              'a_mode' => '0',
              'b_mode' => '100644',
              'new_file' => true,
              'renamed_file' => false,
              'deleted_file' => false,
              'diff' => "@@ -0,0 +1,3 @@\n+# Project\n+\n+This is a test project."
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
          expect(result[:content].first[:text]).to eq('3 files changed')
          expect(result[:structuredContent]).to be_an(Array)
          expect(result[:structuredContent].length).to eq(3)

          # Check first file (modified)
          expect(result[:structuredContent].first['old_path']).to eq('app/models/user.rb')
          expect(result[:structuredContent].first['new_path']).to eq('app/models/user.rb')
          expect(result[:structuredContent].first['new_file']).to be false
          expect(result[:structuredContent].first['deleted_file']).to be false

          # Check third file (new file)
          expect(result[:structuredContent].third['old_path']).to be_nil
          expect(result[:structuredContent].third['new_path']).to eq('README.md')
          expect(result[:structuredContent].third['new_file']).to be true
        end

        it 'makes request with correct URL' do
          service.execute(oauth_token, arguments)

          expect(Gitlab::HTTP).to have_received(:get).with(
            "#{Gitlab.config.gitlab.url}/api/v4/projects/test-project/merge_requests/10/diffs", anything
          )
        end
      end

      context 'with single file change' do
        let(:success) { true }
        let(:response_code) { 200 }
        let(:response_body) do
          [
            {
              'old_path' => 'app/models/user.rb',
              'new_path' => 'app/models/user.rb',
              'new_file' => false,
              'renamed_file' => false,
              'deleted_file' => false,
              'diff' => "@@ -1,4 +1,4 @@\n class User\n-  attr_accessor :name\n+  attr_accessor :name, :email\n end"
            }
          ].to_json
        end

        let(:arguments) do
          { id: 'test-project', merge_request_iid: 10 }
        end

        it 'returns singular file text' do
          result = service.execute(oauth_token, arguments)

          expect(result[:content].first[:text]).to eq('1 file changed')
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
            "#{Gitlab.config.gitlab.url}/api/v4/projects/gitlab-org%2Fgitlab/merge_requests/123456/diffs", anything
          )
        end
      end

      context 'with empty diffs response' do
        let(:success) { true }
        let(:response_code) { 200 }
        let(:response_body) { [].to_json }
        let(:arguments) do
          { id: 'test-project', merge_request_iid: 10 }
        end

        it 'returns success response with empty array' do
          result = service.execute(oauth_token, arguments)

          expect(result[:isError]).to be false
          expect(result[:content].first[:text]).to eq('0 files changed')
          expect(result[:structuredContent]).to eq([])
        end
      end
    end

    context 'with missing required field' do
      let(:arguments) do
        { id: 'test-project' }
      end

      it 'returns validation error' do
        result = service.execute(oauth_token, arguments)

        expect(result[:isError]).to be true
        expect(result[:content].first[:text]).to include('merge_request_iid is missing')
      end
    end
  end
end
