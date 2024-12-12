# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActiveContext::Clients::Opensearch, :opensearch do
  let(:opensearch_client) { described_class.new }
  let(:mock_client) { instance_double(OpenSearch::Client) }
  let(:mock_config) { { some: 'config' } }
  let(:mock_credentials) { instance_double(Aws::Credentials) }
  let(:mock_region) { 'us-west-2' }

  before do
    allow(OpenSearch::Client).to receive(:new).and_return(mock_client)
    allow_any_instance_of(described_class).to receive(:opensearch_config).and_return([mock_config, mock_credentials, mock_region])
  end

  describe '#initialize' do
    it 'creates a new OpenSearch::Client' do
      expect(OpenSearch::Client).to receive(:new).with(mock_config)
      opensearch_client
    end
  end

  describe 'delegated methods' do
    %i[ping info search count cat reindex delete_by_query indices delete cluster tasks bulk].each do |method|
      it "delegates #{method} to the OpenSearch::Client" do
        expect(mock_client).to receive(method)
        opensearch_client.public_send(method)
      end
    end
  end

  describe '#client' do
    it 'uses the opensearch_config method to get configuration' do
      expect_any_instance_of(described_class).to receive(:opensearch_config).and_return([mock_config, mock_credentials, mock_region])
      expect(OpenSearch::Client).to receive(:new).with(mock_config)
      opensearch_client.client
    end

    it 'configures AWS SigV4 authentication' do
      expect(OpenSearch::Client).to receive(:new).with(mock_config) do |&block|
        middleware = double('Middleware')
        expect(middleware).to receive(:request).with(:aws_sigv4, credentials_provider: mock_credentials, service: 'es', region: mock_region)
        block.call(middleware)
        mock_client
      end
      opensearch_client.client
    end
  end
end
